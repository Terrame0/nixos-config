{design-tokens, ...}:
with design-tokens.palette; {
  colors = {
    error = red."#rrggbbaa";
    on_error = neutral-1000."#rrggbbaa";
    error_container = red."#rrggbbaa";
    on_error_container = neutral-1000."#rrggbbaa";

    hover = neutral-800."#rrggbbaa";
    on_hover = neutral-0."#rrggbbaa";
    outline_variant = neutral-800."#rrggbbaa";

    surface = neutral-1000."#rrggbbaa";
    on_surface = neutral-0."#rrggbbaa";
    on_surface_variant = neutral-200."#rrggbbaa";
    surface_container = neutral-800."#rrggbbaa";
    surface_container_high = neutral-1000."#rrggbbaa";
    surface_container_highest = neutral-800."#rrggbbaa";
    surface_container_low = neutral-1000."#rrggbbaa";

    primary = blue."#rrggbbaa";
    on_primary = neutral-1000."#rrggbbaa";
    primary_container = "${blue."#rrggbb"}33";
    on_primary_container = neutral-400."#rrggbbaa";

    secondary = green."#rrggbbaa";
    on_secondary = neutral-1000."#rrggbbaa";
    secondary_container = "${green."#rrggbb"}33";
    on_secondary_container = neutral-400."#rrggbbaa";

    tertiary = purple."#rrggbbaa";
    on_tertiary = neutral-1000."#rrggbbaa";
    tertiary_container = "${purple."#rrggbb"}33";
    on_tertiary_container = neutral-400."#rrggbbaa";

    shadow = "#000000";
    scrim = neutral-1000."#rrggbbaa";
  };
}
