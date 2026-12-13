{ profilePath, homeDirectory, templateDirs }:

with builtins;
with import <nixpkgs/lib>;

let
  profile        = import profilePath;
  templateValues = profile // { HOME = homeDirectory; };

  renderTemplate = file:
    let
      parts = split "[{][{]([A-Za-z_][A-Za-z0-9_.-]*)[}][}]" (readFile file);
      renderPart = part:
        if isString part then part else
          let
            key   = elemAt part 0;
            value = attrByPath (strings.splitString "." key) null templateValues;
          in
          if isString value then value else
            throw "Template ${toString file}: '${key}' must resolve to a string.";
    in concatMapStrings renderPart parts;

  renderDirectory = dir:
    filesystem.listFilesRecursive dir
    |> map (file: {
      name = path.removePrefix dir file;
      value = { origin = file; text = renderTemplate file; };
    })
    |> listToAttrs;
in
seq profile (map renderDirectory templateDirs)
