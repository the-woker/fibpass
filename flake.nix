{
  description = "C++ project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/25.11";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
  in {
    packages.${system}.default = pkgs.stdenv.mkDerivation {
      pname = "fibpass";
      version = "1.0";

      src = pkgs.lib.cleanSourceWith {
        filter = name: _type: let
          base = baseNameOf name;
        in
          base != "build" && base != ".build";
        src = ./.;
      };

      nativeBuildInputs = [
        pkgs.cmake
        pkgs.ninja
      ];

      buildInputs = [
        pkgs.libxcrypt
      ];

      cmakeFlags = [
        "-DCMAKE_BUILD_TYPE=Release"
      ];
    };

    devShells.${system}.default = pkgs.mkShell {
      packages = [
        pkgs.cmake
        pkgs.ninja
        pkgs.gcc
        pkgs.clang-tools
        pkgs.libxcrypt
      ];

      shellHook = ''
        if [ ! -f compile_commands.json ]; then
          echo "Configuring CMake for development..."
          cmake -G Ninja -B build -S . -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
          ln -sf build/compile_commands.json .
        fi
      '';
    };
  };
}
