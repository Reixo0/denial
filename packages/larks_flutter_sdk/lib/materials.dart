/// Shared application materials. Adopt by semantic role; do not duplicate
/// backing colors, opacity calculations or backdrop filters in individual apps.
library;

export 'src/theme/application_material_policy.dart'
    show LarksMaterialBackdrop, LarksMaterialPolicy, LarksMaterialRole;
export 'src/theme/application_theme.dart'
    show
        LarksApplicationColors,
        LarksApplicationTheme,
        LarksApplicationThemeContext;
export 'src/widgets/application_material.dart'
    show LarksApplicationFrame, LarksContentPane, LarksMaterial;
export 'src/widgets/content_switcher.dart' show LarksContentSwitcher;
export 'src/widgets/surface_geometry.dart' show LarksSurfaceGeometry;
