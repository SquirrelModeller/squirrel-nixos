{pkgs, ...}: let
  port = 8888;
  secretEnv = "/var/lib/searx-secret/env";
in {
  services.searx = {
    enable = true;
    environmentFile = secretEnv;

    settings = {
      server = {
        # Only Open WebUI on this host queries it.
        bind_address = "127.0.0.1";
        inherit port;
        # Substituted from secretEnv at startup, so the key stays out of the Nix store.
        secret_key = "$SEARX_SECRET_KEY";
        limiter = false;
        public_instance = false;
      };
      # Open WebUI talks to SearXNG over its JSON API, which is disabled by default.
      search.formats = ["html" "json"];
    };
  };

  # Generates the secret key once; the random value is kept in the state directory.
  systemd.services.searx-init = {
    requires = ["searx-secret.service"];
    after = ["searx-secret.service"];
  };

  systemd.services.searx-secret = {
    description = "Generate SearXNG secret key";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      StateDirectory = "searx-secret";
      StateDirectoryMode = "0700";
    };
    script = ''
      if [ ! -s ${secretEnv} ]; then
        umask 077
        printf 'SEARX_SECRET_KEY=%s\n' "$(${pkgs.openssl}/bin/openssl rand -hex 32)" > ${secretEnv}
      fi
    '';
  };
}
