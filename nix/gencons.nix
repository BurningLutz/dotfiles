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

  rootTemplateDir     = root + /template;
  pkgsetsTemplateDirs = pkgsetsIncluded
                        |> map (p: pkgsetsRootDir + "/${p}/template")
                        |> filter pathExists
                        ;
  templateDirs        = optional (pathExists rootTemplateDir) rootTemplateDir
                        ++ pkgsetsTemplateDirs;

  trySubstitute = v: k:
    if hasAttr k v
       then v.${k}
       else throw "missing profile key `${k}` in ${generators.toPretty {} v}"
    ;
  values = (import (root + /profile.nix)) // { HOME = toString home; };
  render = fp:
    readFile fp
    |> split "[{][{]([^{}]+)[}][}]"
    |> concatMapStrings
       ( part:
         if isString part
            then part
            else strings.splitString "." (head part)
                 |> foldl' trySubstitute values
       )
    ;

  mergeHomefiles = merged: current:
                     let
                       both  = intersectAttrs merged current;
                       names = attrNames both;
                     in
                       if both == {}
                          then merged // current
                          else throw "conflict homefiles: ${toString names}"
                   ;
  filesFrom = dirs: fileSpec:
              dirs
              |> map
                 ( d:
                   filesystem.listFilesRecursive d
                   |> map
                      ( fp:
                        { name  = path.removePrefix d fp;
                          value = fileSpec fp;
                        }
                      )
                   |> listToAttrs
                 )
              ;
  staticFiles   = filesFrom homefileDirs (fp: { source = fp; });
  renderedFiles = filesFrom templateDirs (fp: { text = render fp; });
  homefiles     = foldl' mergeHomefiles {} (staticFiles ++ renderedFiles);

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
}
{
  username      = getEnv "USER";
  homeDirectory = home;
  homefiles     = homefiles;
  extraPackages = { __pretty = x: x; val = extraPkgsSourceCode; };
}
}
''
