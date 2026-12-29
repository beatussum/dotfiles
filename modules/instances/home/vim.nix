{ dotfiles-lib, inputs, ... }:
{
  flake.homeModules.vim =
    let
      module =
        { config, pkgs, ... }:
        let
          cfg = config.programs.nixvim;
        in
        {
          stylix.targets.nixvim.enable = false;

          home.packages = with pkgs; [
            ast-grep
            lldb
          ];

          programs = {
            bash.enable = true;

            nixvim =
              { lib, ... }:
              let
                inherit (lib) getExe getExe';
                inherit (lib.nixvim.utils) mkRaw;
              in
              {
                enable = true;
                clipboard.providers.wl-copy.enable = true;
                defaultEditor = true;
                extraPlugins = with pkgs.vimPlugins; [ webapi-vim ];
                viAlias = true;
                vimAlias = true;
                withPython3 = false;
                withRuby = false;

                colorschemes.onedark = {
                  enable = true;
                  settings.style = "darker";
                };

                dependencies = {
                  fd.enable = true;
                  git.enable = true;
                  ripgrep.enable = true;
                  rust-analyzer.enable = true;
                  tree-sitter.enable = true;
                  yazi.enable = true;
                };

                extraFiles."after/ftplugin/nix.lua".text = ''
                  vim.opt_local.tabstop = 2
                  vim.opt_local.shiftwidth = 2
                  vim.opt_local.expandtab = true
                '';

                globals = with pkgs; {
                  mapleader = " ";
                  maplocalleader = ",";

                  rustc_path = getExe rustc;
                  rustfmt_command = getExe rustfmt;
                  rustfmt_autosave = 1;
                  rustfmt_emit_files = 1;
                  rust_clip_command = getExe' cfg.clipboard.providers.wl-copy.package "wl-copy";
                };

                keymaps =
                  let
                    dap =
                      let
                        map =
                          { action, key }:
                          {
                            action = mkRaw ''function() require("dap").${action}() end'';
                            inherit key;
                            options.desc = action |> lib.replaceString "_" " " |> lib.toSentenceCase;
                          };
                      in
                      [
                        {
                          action = "continue";
                          key = "<F5>";
                        }

                        {
                          action = "step_over";
                          key = "<F10>";
                        }

                        {
                          action = "step_into";
                          key = "<F11>";
                        }

                        {
                          action = "step_out";
                          key = "<F12>";
                        }

                        {
                          action = "toggle_breakpoint";
                          key = "<Leader>db";
                        }
                      ]
                      |> builtins.map map;

                    main = [
                      {
                        action = "<Cmd>GrugFar<CR>";
                        key = "<Leader>r";
                        options.desc = "Open Grug FAR";
                      }

                      {
                        action = "<Cmd>Yazi cwd<CR>";
                        key = "<Leader>y";
                        options.desc = "Open Yazi";
                      }
                    ];
                  in
                  main ++ dap;

                lsp = {
                  codelens.enable = true;
                  completion.enable = true;
                  inlayHints.enable = true;
                  inlineCompletion.enable = true;

                  keymaps = [
                    {
                      key = "gd";
                      lspBufAction = "definition";
                    }
                    {
                      key = "gD";
                      lspBufAction = "references";
                    }
                    {
                      key = "gt";
                      lspBufAction = "type_definition";
                    }
                    {
                      key = "gi";
                      lspBufAction = "implementation";
                    }
                    {
                      key = "K";
                      lspBufAction = "hover";
                    }
                  ];

                  servers = {
                    clangd.enable = true;
                    lua_ls.enable = true;
                    nil_ls.enable = true;
                  };
                };

                opts = {
                  shell = getExe config.programs.bash.package;

                  foldenable = false;
                  foldlevel = 9999;

                  number = true;
                  relativenumber = true;
                };

                performance.byteCompileLua = {
                  enable = true;
                  configs = false;
                  initLua = false;
                  luaLib = true;
                  plugins = true;
                };

                plugins = {
                  bufferline.enable = true;
                  dap-view.enable = true;
                  diffview.enable = true;
                  illuminate.enable = true;
                  gitsigns.enable = true;
                  lsp.enable = true;
                  lualine.enable = true;
                  luasnip.enable = true;
                  marks.enable = true;
                  notify.enable = true;
                  smear-cursor.enable = true;
                  web-devicons.enable = true;

                  avante = {
                    enable = true;

                    settings = {
                      input.provider = "snacks";

                      behaviour = {
                        support_paste_from_clipboard = true;
                        show_token_usage = true;
                      };
                    };
                  };

                  cmp = {
                    enable = true;

                    settings = {
                      snippet.expand = mkRaw ''function(args) require("luasnip").lsp_expand(args.body) end'';

                      mapping = mkRaw ''
                        cmp.mapping.preset.insert {
                          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                          ["<C-f>"] = cmp.mapping.scroll_docs(4),
                          ["<C-j>"] = cmp.mapping.select_next_item(),
                          ["<C-k>"] = cmp.mapping.select_prev_item(),
                          ["<C-Space>"] = cmp.mapping.complete(),
                          ["<C-e>"] = cmp.mapping.abort(),
                          ["<CR>"] = cmp.mapping.confirm { select = true },
                        }
                      '';

                      sources = [
                        { name = "buffer"; }
                        { name = "nvim_lsp"; }
                        { name = "path"; }
                        { name = "treesitter"; }
                      ];
                    };
                  };

                  conform-nvim = {
                    enable = true;

                    settings = {
                      formatters_by_ft.nix = [ "nixfmt" ];
                      formatters.nixfmt.command = lib.getExe pkgs.nixfmt;

                      format_on_save = {
                        timeout_ms = 500;
                        lsp_format = "fallback";
                      };
                    };
                  };

                  dap = {
                    enable = true;

                    signs.dapBreakpoint = {
                      text = "";
                      texthl = "@keyword.debug";
                    };
                  };

                  grug-far = {
                    enable = true;

                    settings = {
                      enabledReplacementInterpreters = [
                        "default"
                        "lua"
                      ];

                      engines = {
                        ripgrep.path = getExe cfg.dependencies.ripgrep.package;
                        astgrep.path = getExe pkgs.ast-grep;
                        astgrep-rules.path = getExe pkgs.ast-grep;
                      };
                    };
                  };

                  neotest = {
                    enable = true;

                    settings = {
                      default_strategy = "dap";
                      adapters = [ ''require("rustaceanvim.neotest")'' ] |> builtins.map mkRaw;
                    };
                  };

                  rustaceanvim = {
                    enable = true;
                    settings.crate-graph.backend = "kitty";
                  };

                  snacks = {
                    enable = true;
                    settings.input.enable = true;
                  };

                  telescope = {
                    enable = true;

                    keymaps = {
                      "<Leader>b" = {
                        action = "buffers";
                        options.desc = "(Telescope) Find open buffers";
                      };

                      "<Leader>f" = {
                        action = "find_files";
                        options.desc = "(Telescope) Find files";
                      };

                      "<Leader>/" = {
                        action = "live_grep";
                        options.desc = "(Telescope) Find a string";
                      };

                      "<Leader>td" = {
                        action = "diagnostics";
                        options.desc = "Find diagnostics";
                      };

                      "<Leader>tt" = {
                        action = "lsp_workspace_symbols";
                        options.desc = "Find LSP document symbols";
                      };
                    };
                  };

                  treesitter = {
                    enable = true;
                    folding.enable = true;
                    highlight.enable = true;
                    indent.enable = true;
                  };

                  which-key = {
                    enable = true;

                    settings.spec = [
                      {
                        __unkeyed = "<Leader>d";
                        group = "Debugging";

                        icon = {
                          icon = "";
                          color = "red";
                        };
                      }

                      {
                        __unkeyed = "<Leader>a";
                        group = "avante.nvim";

                        icon = {
                          icon = "󰚩";
                          color = "purple";
                        };
                      }

                      {
                        __unkeyed = "<Leader>t";
                        group = "Telescope";
                      }

                      {
                        __unkeyed = "<Leader>r";

                        icon = {
                          icon = "󰈞";
                          color = "blue";
                        };
                      }

                      {
                        __unkeyed = "<Leader>y";

                        icon = {
                          icon = "";
                          color = "green";
                        };
                      }
                    ];
                  };

                  yazi = {
                    enable = true;

                    settings = {
                      open_for_directories = true;
                      yazi_floating_window_winblend = 20;
                      use_ya_for_events_reading = true;
                    };
                  };
                };
              };
          };
        };
    in
    dotfiles-lib.mkEnableModule {
      imports = [ inputs.nixvim.homeModules.nixvim ];
      inherit module;
      name = "Vim";
    };
}
