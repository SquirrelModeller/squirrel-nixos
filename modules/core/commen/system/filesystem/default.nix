{
  config.boot = {
    tmp = {
      useTmpfs = true;
      cleanOnBoot = true;
      tmpfsSize = "50%";
    };
  };

  # delete files untouched for n hours
  config.systemd.tmpfiles.rules = [
    "q /tmp 1777 root root 2h"
    # helkos run outputs, own pruning
    # Every machine will inherit this but who gives a shit
    "x /tmp/helkos-runs"
    "x /tmp/helkos-build.lock"
  ];
  config.systemd.timers.systemd-tmpfiles-clean.timerConfig.OnUnitActiveSec = ["" "2h"];
}
