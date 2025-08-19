{ inputs, lib, config, ...  }: let
  inherit (lib) types;
  inherit (lib.options) mkOption literalExpression;

  cfg = config.devshell;
in {
  options = {
    devshell = {
      pkgs = mkOption {
        type = types.functionTo (types.listOf types.package);
        default = ps: [];
      };
    };
  };

  config = {
    perSystem = { lib, config, system, ... }: let
      inherit (builtins) elem;
      inherit (lib) getExe getName;

      pkgs = import inputs.nixpkgs {
        inherit system;

        config = {
          allowUnfreePredicate = pkg: elem (getName pkg) [
            "terraform"
          ];
        };
      };
    in {
      devShells = {
        default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nodejs
          ];
        };
      };
    };
  };
}
