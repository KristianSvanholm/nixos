# NixOS Config

![Rice](./rice.png)

## Hosts

_Mini_ -- Daily driver\
_Homelab_ -- My k3s box\
_Darwin_ -- Work laptop\

## Deploy OS

```
$ sudo nixos-rebuild switch --flake .#mini
```

## Update inputs

Inputs are pinned with [tack](https://github.com/manic-systems/tack) in `.tack/`, and `flake.nix` reads them from there.

```
$ nix run github:manic-systems/tack -- update
$ nix run github:manic-systems/tack -- add <name> github:owner/repo
```

## Generate themes folders

```
$ nix build nixpkgs#base16-schemes
```
