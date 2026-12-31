{osConfig, ...}: {
  autoupdate = false;
  compaction.auto = false;
  model = "deepseek/deepseek-flash";
  plugins = ["@log0u7/opencode-mesh@latest"];
  provider = {
    deepseek = {
      npm = "@ai-sdk/anthropic";
      name = "DeepSeek";
      options = {
        baseURL = "https://api.deepseek.com/anthropic";
        apiKey = "{file:${osConfig.sops.secrets."deepseek-api/key".path}}";
      };
      models = {
        "deepseek-flash" = {
          name = "DeepSeek V4.1 Flash";
          limit = {
            context = 1000000;
            output = 384000;
          };
          options = {
            thinking = {
              type = "enabled";
              budgetTokens = 8192;
            };
          };
        };
      };
    };
  };
}
