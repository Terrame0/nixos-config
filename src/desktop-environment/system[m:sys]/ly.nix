{
  inputs,
  lib,
  design-tokens,
  ...
}: {
  services.displayManager.ly = {
    enable = true;
    settings = let
      styles = {
        regular = "00";
        bold = "01";
        underline = "02";
        reverse = "04";
        italic = "08";
        blink = "10";
      };
      mk-color = style: color: "0x${styles.${style}}${lib.toUpper color."rrggbb"}";
    in
      with design-tokens.palette; {
        show_password_key = null;
        clear_password = true;
        auth_fails = 3;

        animation = "dur_file";
        dur_file_path = toString inputs.blackhole-dur;
        dur_offset_alignment = "center";
        full_color = true;

        bigclock = "en";
        bigclock_seconds = true;
        bigclock_12hr = false;

        fg = mk-color "regular" neutral-0;
        border_fg = mk-color "bold" neutral-400;
        error_fg = mk-color "bold" red;
      };
  };
}
