//! Translucent sheets over the window in front (`protocol/denial-overlay-v1.xml`),
//! as Android's share sheet shows over the app it was opened from.
//!
//! The marked toplevel gets the application window focused at that moment as
//! its transient parent, so the phone draws it as that window's dialog: the
//! parent stays in place and running, and takes the focus back after it.

use super::*;
use smithay::reexports::wayland_server::{Client, DataInit, Dispatch, GlobalDispatch, New, Weak};
use std::sync::Mutex;

pub mod protocol {
    pub mod server {
        #![allow(
            dead_code,
            non_camel_case_types,
            non_upper_case_globals,
            non_snake_case,
            unused_imports,
            unused_unsafe,
            unused_variables,
            clippy::all,
            missing_docs
        )]
        use wayland_server;
        use wayland_server::protocol::*;
        pub mod __interfaces {
            use wayland_server::backend as wayland_backend;
            use wayland_server::protocol::__interfaces::*;
            wayland_scanner::generate_interfaces!("protocol/denial-overlay-v1.xml");
        }
        use self::__interfaces::*;
        wayland_scanner::generate_server_code!("protocol/denial-overlay-v1.xml");
    }
}

use protocol::server::denial_overlay_manager_v1::{self, DenialOverlayManagerV1};

struct OverlayParent(Mutex<Option<Weak<WlSurface>>>);

/// The window a marked toplevel shows over, while that window lives.
pub(super) fn parent(surface: &WlSurface) -> Option<WlSurface> {
    with_states(surface, |states| {
        states
            .data_map
            .get::<OverlayParent>()
            .and_then(|parent| parent.0.lock().ok()?.as_ref()?.upgrade().ok())
    })
}

fn set(surface: &WlSurface, parent: &WlSurface) {
    with_states(surface, |states| {
        states
            .data_map
            .insert_if_missing_threadsafe(|| OverlayParent(Mutex::new(None)));
        if let Some(stored) = states.data_map.get::<OverlayParent>()
            && let Ok(mut value) = stored.0.lock()
        {
            *value = Some(parent.downgrade());
        }
    });
}

pub(super) fn init(display: &DisplayHandle) {
    display.create_global::<RuntimeState, DenialOverlayManagerV1, _>(1, ());
}

impl GlobalDispatch<DenialOverlayManagerV1, ()> for RuntimeState {
    fn bind(
        _state: &mut Self,
        _handle: &DisplayHandle,
        _client: &Client,
        resource: New<DenialOverlayManagerV1>,
        _data: &(),
        data_init: &mut DataInit<'_, Self>,
    ) {
        data_init.init(resource, ());
    }
}

impl Dispatch<DenialOverlayManagerV1, ()> for RuntimeState {
    fn request(
        state: &mut Self,
        _client: &Client,
        _resource: &DenialOverlayManagerV1,
        request: denial_overlay_manager_v1::Request,
        _data: &(),
        _handle: &DisplayHandle,
        _data_init: &mut DataInit<'_, Self>,
    ) {
        let denial_overlay_manager_v1::Request::ShowOverFocused { surface } = request else {
            return;
        };
        let Some(frontend) = state.wayland.as_ref() else {
            return;
        };
        // The keyboard's window, else the top app window shown on the
        // phone: a touch on the shell (the copy chip) can take the keyboard.
        let focused = frontend
            .seat
            .get_keyboard()
            .and_then(|keyboard| keyboard.current_focus())
            .and_then(|focused| focused.wl_surface().map(|surface| surface.into_owned()))
            .and_then(|focused| frontend.owning_toplevel_surface(&focused))
            .filter(|parent| *parent != surface)
            .filter(|parent| frontend.window_for_root_surface(parent).is_some());
        let parent = focused.or_else(|| {
            frontend
                .space
                .elements()
                .filter(|window| window.toplevel().is_some() && frontend.window_on_phone(window))
                .filter_map(|window| frontend.window_root_surface(window))
                // New toplevels join the space before their first buffer.
                .filter(|root| *root != surface)
                .filter(|root| !frontend.surface_is_minimized(&root.id()))
                .last()
        });
        let Some(parent) = parent else {
            tracing::info!(surface = ?surface.id(), "overlay without a window in front");
            return;
        };
        tracing::info!(surface = ?surface.id(), parent = ?parent.id(), "overlay over the window in front");
        set(&surface, &parent);
        // Already in the space: place and stack it as a parent change would.
        if let Some(frontend) = state.wayland.as_mut()
            && let Some(window) = frontend.window_for_root_surface(&surface)
        {
            frontend.reconcile_xdg_parent_change(&window);
        }
    }
}
