{inputs, ...}: {
  imports = [inputs.luciole.homeModules.default];
  programs.luciole = {
    enable = true;
    settings = {
      browser = {
        grid_icon_size = 64;
        miller_icon_size = 24;
        list_icon_size = 24;

        density = "compact";
        compact_menus = true;

        hidden_last = true;
        directories_first = true;
        miller_show_parents = false;
        always_show_tab_bar = false;
        selection_gutters = false;
        show_preview = false;
        typing_mode = "typeahead";
      };
    };
  };
}
