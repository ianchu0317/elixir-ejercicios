defmodule RequestOptions do
  @defaults [timeout: 5000, retries: 3, ssl: true]

  def timeout_ms(opts) do
    Keyword.get(opts, :timeout, 5000)
  end

  def with_defaults(opts) do
    Keyword.merge(@defaults, opts)
  end
end
