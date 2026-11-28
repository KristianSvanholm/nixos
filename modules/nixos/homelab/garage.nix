{
  config,
  lib,
  pkgs,
  ...
}: let
  dir = "/mnt/hdd/backups/garage";
in {
  services.garage = {
    enable = true;
    package = pkgs.garage_2;
    # GARAGE_RPC_SECRET=<openssl rand -hex 32>; not managed by nix, must exist before the first switch
    environmentFile = "/var/lib/secrets/garage.env";
    settings = {
      replication_factor = 1;
      metadata_dir = "/var/lib/garage/meta";
      data_dir = "${dir}/data";
      # jottad copies these, never the live db
      metadata_snapshots_dir = "${dir}/meta-snapshots";
      metadata_auto_snapshot_interval = "6h";
      rpc_bind_addr = "127.0.0.1:3901";
      rpc_public_addr = "127.0.0.1:3901";
      s3_api = {
        api_bind_addr = "[::]:3900";
        # what every client defaults to
        s3_region = "us-east-1";
      };
    };
  };

  # static user, so the hdd dirs keep an owner and jottad can read them through the group
  systemd.services.garage = {
    unitConfig.RequiresMountsFor = "/mnt/hdd";
    serviceConfig = {
      DynamicUser = false;
      User = "garage";
      Group = "garage";
      UMask = "0027";
      # garage creates data/ and meta-snapshots/ itself
      ReadWritePaths = lib.mkForce [dir];
    };
  };
  users.users.garage = {
    isSystemUser = true;
    group = "garage";
  };
  users.groups.garage = {};
  users.users.${config.user.name}.extraGroups = ["garage"];

  # tmpfiles won't descend from the krs-owned backups/ into a garage-owned dir
  systemd.tmpfiles.rules = ["d ${dir} 0750 garage garage -"];

  # pods on hl-1 show up as 192.168.3.91 (flannel snat); pods on hl-0 keep their pod ip
  networking.firewall.extraCommands = lib.concatMapStrings (src: ''
    iptables -A nixos-fw -p tcp --dport 3900 -s ${src} -j nixos-fw-accept
  '') (config.homelab.nodes ++ ["10.42.0.0/16"]);
}
