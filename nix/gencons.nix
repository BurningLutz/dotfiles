with builtins;
with import <nixpkgs/lib>;

let
  root = /. + getEnv "DOTFILES_ROOT";
  home = /. + getEnv "HOME";

  pkgsetsRootDir   = root + /nix/pkgsets;
  pkgsetsStatePath = home + /.local/state/dotfiles/pkgsets;
  pkgsetsIncluded  = (
                       if pathExists pkgsetsStatePath
                          then readFile pkgsetsStatePath
                          else ""
                     )
                     |> strings.splitString "\n"
                     |> filter (c: c != "")
                     ;

  rootHomefileDir     = root + /home;
  pkgsetsHomefileDirs = pkgsetsIncluded
                        |> map (p: pkgsetsRootDir + "/${p}/home")
                        |> filter pathExists
                        ;
  homefileDirs        = [rootHomefileDir] ++ pkgsetsHomefileDirs;

  staticFiles = homefileDirs
              |> map
                 ( d:
                   filesystem.listFilesRecursive d
                   |> map
                      ( fp:
                        { name  = path.removePrefix d fp;
                          value = { source = fp; };
                        }
                      )
                   |> listToAttrs
                 )
              ;

  templateDirs = [ (root + /template) ]
    ++ map (p: pkgsetsRootDir + "/${p}/template") pkgsetsIncluded
    |> filter pathExists
    ;

  renderedFiles = import ./render-templates.nix {
    profilePath = root + /profile.nix;
    homeDirectory = getEnv "HOME";
    inherit templateDirs;
  };

  filesByTarget = zipAttrs (staticFiles ++ renderedFiles);
  conflicts = filterAttrs (_: files: length files > 1) filesByTarget;
  homefiles =
    if conflicts == {} then
      mapAttrs (_: files: removeAttrs (head files) [ "origin" ]) filesByTarget
    else
      let
        describeConflict = target: files:
          "${target}: ${concatMapStringsSep " and " (file: toString (file.origin or file.source)) files}";
      in throw "conflict homefiles:\n${concatStringsSep "\n" (mapAttrsToList describeConflict conflicts)}";

  pkgFiles = pkgsetsIncluded
             |> map (d: pkgsetsRootDir + "/${d}/packages.nix")
             |> filter pathExists
             ;
  indent = sameline: w: lines:
    lines
    |> lists.imap0
       ( i: l:
         if sameline && i == 0
            then l
            else strings.replicate w " " + l
       )
    ;
  exactPrintPkgSource = fp:
    [
      ["("]
      (
        [
          ["("]
          (
            readFile fp
            |> strings.splitString "\n"
            |> filter (l: l != "")
            |> indent false 2
          )
          [")"]
          ["pkgs"]
        ]
        |> concatLists
        |> indent false 2
      )
      [")"]
    ]
    |> concatLists
    |> indent false 2
    ;
  extraPkgsSourceCode =
    [
      ["concatLists ["]
      (concatMap exactPrintPkgSource pkgFiles)
      ["]"]
    ]
    |> concatLists
    |> indent true 2
    |> concatStringsSep "\n"
    ;
in
''
pkgs:
with builtins;

${
generators.toPretty
{
  allowPrettyValues = true;
  # Nix indented strings strip leading whitespace shared by all lines.
  multiline = false;
}
{
  username      = getEnv "USER";
  homeDirectory = home;
  homefiles     = homefiles;
  extraPackages = { __pretty = x: x; val = extraPkgsSourceCode; };
}
}
''
