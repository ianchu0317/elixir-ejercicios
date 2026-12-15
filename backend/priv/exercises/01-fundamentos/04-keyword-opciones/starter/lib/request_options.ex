defmodule RequestOptions do
  @defaults [timeout: 5000, retries: 3, ssl: true]

  def timeout_ms(opts) do
    # Completar usando Keyword.get/3
    _ = opts
    :todo
  end

  def with_defaults(opts) do
    # Completar combinando @defaults con opts
    _ = {@defaults, opts}
    :todo
  end
end
