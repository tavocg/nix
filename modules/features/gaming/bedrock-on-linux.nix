{ inputs, ... }: {
    flake.nixosModules.gamingBedrockOnLinux = { pkgs, ... }: {
        environment.systemPackages = [
            inputs.bedrock-on-linux.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
    };
}
