{
  description = "Homelab infrastructure managed with OpenTofu";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    mcp-servers-nix = {
      url = "github:natsukium/mcp-servers-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agent-skills-nix = {
      url = "github:Kyure-A/agent-skills-nix";
    };
    cloudflare-skills = {
      url = "github:cloudflare/skills";
      flake = false;
    };
    hashicorp-agent-skills = {
      url = "github:hashicorp/agent-skills";
      flake = false;
    };
    aws-agent-skills = {
      url = "github:itsmostafa/aws-agent-skills";
      flake = false;
    };
    nur-packages = {
      url = "github:yutakobayashidev/nur-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      flake-parts,
      mcp-servers-nix,
      agent-skills-nix,
      cloudflare-skills,
      hashicorp-agent-skills,
      aws-agent-skills,
      nur-packages,
      git-hooks,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        mcp-servers-nix.flakeModule
        git-hooks.flakeModule
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          config,
          pkgs,
          system,
          ...
        }:
        let
          agentLib = agent-skills-nix.lib.agent-skills;
          mkProvider = pkgs.opentofu.plugins.mkProvider;

          sources = {
            cloudflare = {
              path = cloudflare-skills;
            };
            hashicorp = {
              path = hashicorp-agent-skills;
            };
            aws = {
              path = aws-agent-skills;
            };
          };

          catalog = agentLib.discoverCatalog sources;
          allowlist = agentLib.allowlistFor {
            inherit catalog sources;
            enableAll = true;
          };
          selection = agentLib.selectSkills {
            inherit catalog allowlist sources;
            skills = { };
          };
          bundle = agentLib.mkBundle { inherit pkgs selection; };
          localTargets = builtins.mapAttrs (
            _: target:
            target
            // {
              enable = true;
            }
          ) agentLib.defaultLocalTargets;
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config = {
              # checkov requires python-ecdsa, which nixpkgs marks insecure (CVE-2024-23342).
              # The name embeds the default Python version; update it when nixpkgs bumps Python.
              permittedInsecurePackages = [
                "python3.14-ecdsa-0.19.2"
              ];
            };
          };

          mcp-servers = {
            programs.terraform.enable = true;

            settings.servers = {
              cloudflare-docs = {
                type = "http";
                url = "https://docs.mcp.cloudflare.com/mcp";
              };
            };

            flavors = {
              claude-code.enable = true;
              opencode.enable = true;
            };
          };

          pre-commit = {
            check.enable = false;
            settings.hooks = {
              convco.enable = true;
            };
          };

          devShells.default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              cf
              cf-terraforming
              conftest
              jq
              (opentofu.withPlugins (p: [
                # Built from source because nixpkgs lags behind: 5.28.0 fixed spurious
                # dns_record updates, and 5.30.0 adds billing_budget_alert to
                # notification_policy (#61). Switch back to p.cloudflare_cloudflare once
                # nixpkgs ships >= 5.30.
                (mkProvider {
                  mkProviderGoModule = pkgs.buildGo127Module;
                  owner = "cloudflare";
                  repo = "terraform-provider-cloudflare";
                  rev = "v5.30.0";
                  hash = "sha256-w/1x9WJJWg5cs7zlIqgd3R9vr4h1Ff+jCZ4grz0YE7k=";
                  vendorHash = "sha256-bQzew8xrfhgQZ6hotcoyoy6b95DW77Sy3gIXk86K4nM=";
                  spdx = "Apache-2.0";
                  homepage = "https://registry.terraform.io/providers/cloudflare/cloudflare";
                  provider-source-address = "registry.opentofu.org/cloudflare/cloudflare";
                })
                p.digitalocean_digitalocean
                p.integrations_github
                p.hashicorp_google
                (mkProvider {
                  mkProviderGoModule = pkgs.buildGo126Module;
                  owner = "supabase";
                  repo = "terraform-provider-supabase";
                  rev = "v1.11.0";
                  hash = "sha256-GBSGZvpVLIxxH5HtAU4UkOr4BctMqVOsbFy1sA3U0NQ=";
                  vendorHash = "sha256-Ceo79vpJdVx3CzBi5t1opVjWFk78e4k6M9FwIWokHEA=";
                  spdx = "MPL-2.0";
                  homepage = "https://registry.terraform.io/providers/supabase/supabase";
                  provider-source-address = "registry.opentofu.org/supabase/supabase";
                })
                (mkProvider {
                  mkProviderGoModule = pkgs.buildGo126Module;
                  owner = "openai";
                  repo = "terraform-provider-openai";
                  rev = "v1.4.0";
                  hash = "sha256-bstRwvxFFtsRBn5IEIDal1roGs4bfjc2pDDYnUN/f4c=";
                  vendorHash = "sha256-hAc0DESZcBMXPCGCcC36Wx9/dyb1DYo85eJPjLIhwbc=";
                  spdx = "Apache-2.0";
                  homepage = "https://registry.terraform.io/providers/openai/openai";
                  provider-source-address = "registry.opentofu.org/openai/openai";
                })
                (mkProvider {
                  mkProviderGoModule = pkgs.buildGo126Module;
                  owner = "Lucky3028";
                  repo = "terraform-provider-discord";
                  rev = "v2.7.0";
                  hash = "sha256-e+LqaGjj8dqVZG8xOqcvz6ZS8XM3xoybJBusCA7xe1M=";
                  vendorHash = "sha256-lb2FVsNak7USqUmzV++zQ0htNHPEYnCUZgTdw3sm7ag=";
                  spdx = "GPL-3.0-only";
                  homepage = "https://registry.terraform.io/providers/Lucky3028/discord";
                  provider-source-address = "registry.terraform.io/Lucky3028/discord";
                })
              ]))
              rclone
              regal
              tflint
              nur-packages.packages.${pkgs.system}.tfmv
              checkov
              trivy
              nur-packages.packages.${pkgs.system}.pike
            ];
            buildInputs = config.mcp-servers.packages;
            shellHook =
              config.mcp-servers.shellHook
              + agentLib.mkShellHook {
                inherit pkgs bundle;
                targets = localTargets;
              };
          };

          # CI for the GitHub repository roots. The lock files record the hash of
          # the nixpkgs provider build, so CI must use the same build. Everything
          # here comes from the nixpkgs binary cache.
          devShells.github-ci = pkgs.mkShellNoCC {
            packages = with pkgs; [
              conftest
              (opentofu.withPlugins (p: [ p.integrations_github ]))
            ];
          };
        };
    };
}
