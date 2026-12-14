//! Optional host dismissal feedback, added for LarksDroid's Android IME lifecycle.
//! No application-specific routing: the normal active text-input owns the event.
use super::*;

mod protocol {
    #![allow(
        dead_code,
        non_camel_case_types,
        non_upper_case_globals,
        non_snake_case,
        unused_imports,
        unused_unsafe,
        unused_variables,
        clippy::all
    )]
    use smithay::reexports::wayland_protocols::wp::text_input::zv3::server::*;
    use wayland_server;
    pub mod __interfaces {
        use smithay::reexports::wayland_protocols::wp::text_input::zv3::server::__interfaces::*;
        use wayland_server::backend as wayland_backend;
        wayland_scanner::generate_interfaces!("protocol/larks-text-input-panel-v1.xml");
    }
    use self::__interfaces::*;
    wayland_scanner::generate_server_code!("protocol/larks-text-input-panel-v1.xml");
}
use protocol::{
    larks_text_input_panel_manager_v1::{self as manager, LarksTextInputPanelManagerV1},
    larks_text_input_panel_v1::{self as panel, LarksTextInputPanelV1},
};

#[derive(Debug)]
pub(super) struct PanelFeedback {
    _global: GlobalId,
    resources: Vec<(LarksTextInputPanelV1, ObjectId)>,
}

impl PanelFeedback {
    pub(super) fn new(display: &DisplayHandle) -> Self {
        Self {
            _global: display.create_global::<RuntimeState, LarksTextInputPanelManagerV1, _>(1, ()),
            resources: Vec::new(),
        }
    }

    pub(super) fn dismiss(&self, text_input: &ObjectId, serial: u32) {
        for (panel, owner) in &self.resources {
            if owner == text_input {
                panel.dismissed(serial);
            }
        }
    }
}

impl GlobalDispatch<LarksTextInputPanelManagerV1, ()> for RuntimeState {
    fn bind(
        _: &mut Self,
        _: &DisplayHandle,
        _: &Client,
        resource: New<LarksTextInputPanelManagerV1>,
        _: &(),
        data: &mut DataInit<'_, Self>,
    ) {
        data.init(resource, ());
    }
}

impl Dispatch<LarksTextInputPanelManagerV1, ()> for RuntimeState {
    fn request(
        state: &mut Self,
        client: &Client,
        resource: &LarksTextInputPanelManagerV1,
        request: manager::Request,
        _: &(),
        _: &DisplayHandle,
        data: &mut DataInit<'_, Self>,
    ) {
        if let manager::Request::GetPanel { id, text_input } = request {
            let Some(frontend) = state.wayland.as_mut() else {
                return;
            };
            let manager = &mut frontend.text_input;
            let owner = text_input.id();
            if text_input
                .client()
                .is_none_or(|peer| peer.id() != client.id())
                || !manager.resources.iter().any(|input| input.id() == owner)
                || manager
                    .panels
                    .resources
                    .iter()
                    .any(|(_, input)| input == &owner)
                || manager.panels.resources.len() >= MAX_TEXT_INPUTS
            {
                resource.post_error(
                    manager::Error::InvalidTextInput,
                    "invalid or duplicate text input",
                );
                return;
            }
            manager.panels.resources.push((data.init(id, ()), owner));
        }
    }
}

impl Dispatch<LarksTextInputPanelV1, ()> for RuntimeState {
    fn request(
        _: &mut Self,
        _: &Client,
        _: &LarksTextInputPanelV1,
        _: panel::Request,
        _: &(),
        _: &DisplayHandle,
        _: &mut DataInit<'_, Self>,
    ) {
    }

    fn destroyed(state: &mut Self, _: ClientId, resource: &LarksTextInputPanelV1, _: &()) {
        if let Some(frontend) = state.wayland.as_mut() {
            frontend
                .text_input
                .panels
                .resources
                .retain(|(panel, _)| panel != resource);
        }
    }
}
