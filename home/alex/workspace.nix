{ pkgs, ... }:
let
  inherit (import ./repositories.nix) repositories worktrees;
  inherit (pkgs.lib) concatMapStringsSep escapeShellArgs mapAttrsToList;
  addWorktrees = repo: branches:
    let
      pairs = mapAttrsToList (folder: branch: [ folder branch ]) branches;
    in
    "worktrees ${escapeShellArgs ([ repo ] ++ builtins.concatLists pairs)}";
in
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "setup-code";
      runtimeInputs = [ pkgs.git ];
      text = ''
        mkdir -p "$HOME/code"
        cd "$HOME/code"

        exists() { [[ -e "$1" || -L "$1" ]]; }

        clone() {
          local name="''${1##*/}"
          if ! exists "$name"; then
            git clone "git@github.com:$1.git" "$name"
          fi
        }

        worktrees() {
          local name="''${1##*/}" url="git@github.com:$1.git"
          local repo="$name/repo.git" dir branch fresh=false
          shift

          if ! exists "$name"; then
            git clone --bare -c 'remote.origin.fetch=+refs/heads/*:refs/remotes/origin/*' "$url" "$repo"
            fresh=true
          elif [[ -L "$name" || -L "$repo" || ! -d "$repo" ||
                  $(git --git-dir="$repo" rev-parse --is-bare-repository) != true ||
                  $(git --git-dir="$repo" config remote.origin.url) != "$url" ]]; then
            echo "Skipping unexpected directory: $name" >&2
            return
          fi

          while (( $# )); do
            dir="$name/$1"
            branch="$2"
            shift 2
            if exists "$dir"; then continue; fi
            if git --git-dir="$repo" show-ref --verify --quiet "refs/heads/$branch"; then
              git --git-dir="$repo" worktree add "$dir" "$branch"
              if [[ "$fresh" == true ]]; then
                git -C "$dir" branch --set-upstream-to="origin/$branch"
              fi
            elif git --git-dir="$repo" show-ref --verify --quiet "refs/remotes/origin/$branch"; then
              git --git-dir="$repo" worktree add --track -b "$branch" "$dir" "origin/$branch"
            elif [[ "$branch" == "''${dir##*/}" ]]; then
              git --git-dir="$repo" worktree add --no-track -b "$branch" "$dir" HEAD
            else
              echo "Missing branch $branch for $dir" >&2
              return 1
            fi
          done
        }

        ${builtins.concatStringsSep "\n" (mapAttrsToList addWorktrees worktrees)}
        ${concatMapStringsSep "\n" (repo: "clone ${escapeShellArgs [ repo ]}") repositories}
      '';
    })
  ];
}
