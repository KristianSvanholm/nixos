{...}: {
  imports = [
    ../home.nix
    ../../modules/home/dev.nix
  ];

  git.email = "kristian.svanholm@statnett.no";
  git.localSSHKey = true;
}
