{ pkgs, lib, ... }:
let
  model = "qwen3.6:35b-a3b";
  port = 8080;
  webuiPort = 8081;
  searxPort = 8888;
  browserPort = 8931;
  onDemand = {
    wantedBy = lib.mkForce [ ];
    unitConfig.StopWhenUnneeded = true;
  };
in
{
  services.ollama.loadModels = [ model ];

  services.searx = {
    enable = true;
    settings = {
      server = {
        bind_address = "127.0.0.1";
        port = searxPort;
        secret_key = "localhost-only";
        limiter = false;
      };
      search.formats = [
        "html"
        "json"
      ];
    };
  };

  services.open-webui = {
    enable = true;
    host = "127.0.0.1";
    port = webuiPort;
    environment = {
      SCARF_NO_ANALYTICS = "True";
      DO_NOT_TRACK = "True";
      ANONYMIZED_TELEMETRY = "False";
      ENABLE_PERSISTENT_CONFIG = "False";
      WEBUI_AUTH = "False";
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      ENABLE_OPENAI_API = "False";
      DEFAULT_MODELS = model;
      ENABLE_WEB_SEARCH = "True";
      WEB_SEARCH_ENGINE = "searxng";
      SEARXNG_QUERY_URL = "http://127.0.0.1:${toString searxPort}/search";
      WEB_SEARCH_RESULT_COUNT = "5";
      TOOL_SERVER_CONNECTIONS = builtins.toJSON [
        {
          type = "mcp";
          url = "http://127.0.0.1:${toString browserPort}/mcp";
          auth_type = "none";
          config.enable = true;
          info = {
            id = "browser";
            name = "Browser";
          };
        }
      ];
    };
  };

  systemd.services.searx = onDemand;

  systemd.services.ai-browser = onDemand // {
    description = "Headless browser the local AI can drive";
    serviceConfig = {
      ExecStart = "${lib.getExe pkgs.playwright-mcp} --headless --host 127.0.0.1 --port ${toString browserPort}";
      DynamicUser = true;
      StateDirectory = "ai-browser";
      Environment = "HOME=/var/lib/ai-browser";
    };
  };

  systemd.services.open-webui = onDemand // {
    wants = [
      "searx.service"
      "ai-browser.service"
    ];
    after = [
      "searx.service"
      "ai-browser.service"
    ];
    serviceConfig = {
      ExecStartPost = "${lib.getExe pkgs.curl} -sf --retry 300 --retry-connrefused --retry-delay 1 -o /dev/null http://127.0.0.1:${toString webuiPort}/health";
      TimeoutStartSec = "10min";
    };
  };

  systemd.sockets.local-ai = {
    wantedBy = [ "sockets.target" ];
    listenStreams = [ "127.0.0.1:${toString port}" ];
  };

  systemd.services.local-ai = {
    requires = [ "open-webui.service" ];
    after = [ "open-webui.service" ];
    serviceConfig.ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd --exit-idle-time=30min 127.0.0.1:${toString webuiPort}";
  };

  environment.systemPackages = [
    (pkgs.makeDesktopItem {
      name = "local-ai";
      desktopName = "Local AI";
      exec = "xdg-open http://127.0.0.1:${toString port}";
      icon = "applications-science";
      categories = [ "Utility" ];
    })
  ];
}
