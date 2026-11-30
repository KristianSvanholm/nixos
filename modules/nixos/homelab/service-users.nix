# One group per k3s namespace, one user per deployment.
{lib, ...}:
with lib; let
  namespaces = {
    media = {
      gid = 1500;
      users = {
        jellyfin = 1600;
        sonarr = 1601;
        anime-sonarr = 1602;
        radarr = 1603;
        prowlarr = 1606;
        qbit = 1607;
        sabnzbd = 1608;
        seerr = 1609;
        configarr = 1613;
        silo = 1614;
      };
    };
    immich = {
      gid = 1502;
      users.immich = 1630;
    };
    minecraft = {
      gid = 1505;
      users.minecraft = 1660;
    };
    search = {
      gid = 1506;
      users.hister = 1670;
    };
    adguard = {
      gid = 1508;
      users = {
        adguard = 1690;
        adguardhome-sync = 1691;
      };
    };
    crowdsec = {
      gid = 1510;
      users.crowdsec-ui = 1710;
    };
  };
in {
  users.groups = mapAttrs (_: ns: {inherit (ns) gid;}) namespaces;

  users.users =
    concatMapAttrs (
      nsName: ns:
        mapAttrs (user: uid: {
          isSystemUser = true;
          inherit uid;
          group = nsName;
          description = "k3s ${nsName}/${user}";
        })
        ns.users
    )
    namespaces;
}
