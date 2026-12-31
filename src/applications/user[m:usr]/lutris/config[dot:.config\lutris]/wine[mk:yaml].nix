{...}: {
  system = {
    disable_runtime = true;
    env = {
      GIO_EXTRA_MODULES = "";
      GI_TYPELIB_PATH = "";
      GSETTINGS_SCHEMA_DIR = "";
      LD_LIBRARY_PATH = "";
    };
  };
}
