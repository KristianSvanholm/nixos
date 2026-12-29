# Names for the ids that own files on the NFS exports; uids/gids are set in the k3s manifests.
{
  users.groups.media.gid = 1500;

  users.users.sabnzbd = {
    isSystemUser = true;
    uid = 1608;
    group = "media";
    description = "k3s media/sabnzbd";
  };
}
