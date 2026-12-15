{...}: let
  port = 8080;
in {
  services.open-webui = {
    enable = true;
    host = "0.0.0.0";
    inherit port;

    environment = {
      # Local Ollama (modules/services/ollama.nix binds 127.0.0.1:11434).
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      SCARF_NO_ANALYTICS = "True";
      DO_NOT_TRACK = "True";
      ANONYMIZED_TELEMETRY = "False";
    };
  };

  # Only reachable over wg0 (e.g. an iris reverse proxy), not the LAN or the internet.
  networking.firewall.interfaces.wg0.allowedTCPPorts = [port];
}
