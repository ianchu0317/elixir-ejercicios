# Script que ejecuta la VM aislada. Agrega al code path las dependencias
# precompiladas del sandbox y delega en DojoRunner.Main.
sandbox = System.get_env("DOJO_SANDBOX_DIR", Path.expand("..", __DIR__))

sandbox
|> Path.join("_build/prod/lib/*/ebin")
|> Path.wildcard()
|> Code.prepend_paths()

DojoRunner.Main.run(System.argv())
