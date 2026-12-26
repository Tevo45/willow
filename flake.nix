{
  description = "A window manager of sorts?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-ada.url = "github:andrewathalye/nix-ada";
  };

  outputs = { self, nixpkgs, nix-ada }:
    let
      systems = [ "x86_64-linux" ];

      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system:
          f {
            pkgs = import nixpkgs { inherit system; };
            adaPkgs = nix-ada.packages.${system};
          });
    in
      {
        devShells = forAllSystems ({ pkgs, adaPkgs, ... }:
          let
            runtimeLibs = with pkgs; [ libGL mesa wayland libxkbcommon ];
          in
          {
            default = pkgs.mkShell {
              packages = (with pkgs; [
                raylib
                gnat gprbuild
                pkg-config
                wayland-scanner
                (sbcl.withPackages (ps: with ps; [
                  alexandria serapeum adopt plump trivial-indent with-user-abort
                ]))
              ]) ++ (with adaPkgs; [
                ada-language-server
              ]);

              # ugh
              LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath runtimeLibs;
              LIBGL_DRIVERS_PATH = "${pkgs.mesa}/lib/dri";
              __EGL_VENDOR_LIBRARY_DIRS = "${pkgs.mesa}/share/glvnd/egl_vendor.d";
            };
          });
      };
}
