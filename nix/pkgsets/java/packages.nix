pkgs: with pkgs; [
  ( maven.override
      { jdk_headless = openjdk25_headless;
      }
  )
  ( jdt-language-server.override
      { jdk25 = openjdk25_headless;
      }
  )
]
