{
  config,
  lib,
  ...
}: let
  owner = config.users.users.${config.user.name};
  # the only nfs clients; all reserved in the router
  cluster = ["192.168.3.112" "192.168.3.91"];
  mini = "192.168.1.42";
  base = "rw,sync,no_subtree_check";
  exportTo = clients: opts: lib.concatMapStringsSep " " (c: "${c}(${opts})") clients;

  # no_root_squash because linuxserver entrypoints run as root before dropping
  # to PUID
  app = clients: fsid: exportTo clients "${base},no_root_squash,fsid=${toString fsid}";
in {
  services.nfs.server = {
    enable = true;

    exports = ''
      /mnt/hdd/jelly ${app (cluster ++ [mini]) 1}
      /mnt/hdd/media ${app (cluster ++ [mini]) 7}
      /mnt/hdd/immich ${app cluster 2}
      /mnt/hdd/share ${exportTo [mini] "${base},fsid=6"}
    '';
  };

  # every client is v4; v3 would also drag in rpcbind, statd and lockd
  services.nfs.settings.nfsd.vers3 = false;

  systemd.tmpfiles.rules = let
    o = "${config.user.name} ${owner.group}";
  in [
    # root-owned, or tmpfiles refuses to descend into the rules below
    "d /mnt/hdd 0775 root ${owner.group} -"
    "d /mnt/hdd/share 0755 ${o} -"
    "d /mnt/hdd/media 2775 ${config.user.name} media -"
  ];

  networking.firewall.allowedTCPPorts = [2049];
}
