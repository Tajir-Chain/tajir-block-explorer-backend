# SPDX-License-Identifier: LicenseRef-Blockscout
defmodule BlockScoutWeb.API.V2.PolygonZkevmController do
  use BlockScoutWeb, :controller

  import BlockScoutWeb.Chain,
    only: [
      paginate_list: 3,
      paging_options: 1
    ]

  alias Explorer.Chain.PolygonZkevm.Reader

  @api_true [api?: true]

  action_fallback(BlockScoutWeb.API.V2.FallbackController)

  @batch_necessity_by_association %{
    :sequence_transaction => :optional,
    :verify_transaction => :optional,
    :l2_transactions => :optional
  }

  @batches_necessity_by_association %{
    :sequence_transaction => :optional,
    :verify_transaction => :optional
  }

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/batches/:batch_number` endpoint.
  """
  @spec batch(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def batch(conn, %{"batch_number" => batch_number} = _params) do
    case Reader.batch(
           batch_number,
           necessity_by_association: @batch_necessity_by_association,
           api?: true
         ) do
      {:ok, batch} ->
        conn
        |> put_status(200)
        |> render(:zkevm_batch, %{batch: batch})

      {:error, :not_found} = res ->
        res
    end
  end

  @doc """
    Function to handle GET requests to `/api/v2/main-page/zkevm/batches/latest-number` endpoint.
  """
  @spec batch_latest_number(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def batch_latest_number(conn, _params) do
    conn
    |> put_status(200)
    |> render(:zkevm_batch_latest_number, %{number: batch_latest_number()})
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/batches` endpoint.
  """
  @spec batches(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def batches(conn, params) do
    batches_options =
      params
      |> paging_options()
      |> Keyword.put(:necessity_by_association, @batches_necessity_by_association)
      |> Keyword.merge(@api_true)

    {batches, next_page_params} =
      batches_options
      |> Reader.batches()
      |> paginate_list(params, batches_options[:paging_options])

    conn
    |> put_status(200)
    |> render(:zkevm_batches, %{
      batches: batches,
      next_page_params: next_page_params
    })
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/batches/count` endpoint.
  """
  @spec batches_count(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def batches_count(conn, _params) do
    conn
    |> put_status(200)
    |> render(:zkevm_batches_count, %{count: batch_latest_number()})
  end

  @doc """
    Function to handle GET requests to `/api/v2/main-page/zkevm/batches/confirmed` endpoint.
  """
  @spec batches_confirmed(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def batches_confirmed(conn, _params) do
    batches =
      []
      |> Keyword.put(:necessity_by_association, @batches_necessity_by_association)
      |> Keyword.merge(@api_true)
      |> Keyword.put(:confirmed?, true)
      |> Reader.batches()

    conn
    |> put_status(200)
    |> render(:zkevm_batches, %{batches: batches})
  end

  defp batch_latest_number do
    case Reader.batch(:latest, api?: true) do
      {:ok, batch} -> batch.number
      {:error, :not_found} -> 0
    end
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/deposits` endpoint.
  """
  @spec deposits(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def deposits(conn, params) do
    deposits_options =
      params
      |> paging_options()
      |> Keyword.merge(@api_true)

    {deposits, next_page_params} =
      deposits_options
      |> Reader.deposits()
      |> paginate_list(params, deposits_options[:paging_options])

    conn
    |> put_status(200)
    |> render(:polygon_zkevm_bridge_items, %{
      items: deposits,
      next_page_params: next_page_params
    })
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/deposits/count` endpoint.
  """
  @spec deposits_count(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def deposits_count(conn, _params) do
    count = Reader.deposits_count(@api_true)

    conn
    |> put_status(200)
    |> render(:polygon_zkevm_bridge_items_count, %{count: count})
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/withdrawals` endpoint.
  """
  @spec withdrawals(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def withdrawals(conn, params) do
    withdrawals_options =
      params
      |> paging_options()
      |> Keyword.merge(@api_true)

    {withdrawals, next_page_params} =
      withdrawals_options
      |> Reader.withdrawals()
      |> paginate_list(params, withdrawals_options[:paging_options])

    conn
    |> put_status(200)
    |> render(:polygon_zkevm_bridge_items, %{
      items: withdrawals,
      next_page_params: next_page_params
    })
  end

  @doc """
    Function to handle GET requests to `/api/v2/zkevm/withdrawals/count` endpoint.
  """
  @spec withdrawals_count(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def withdrawals_count(conn, _params) do
    count = Reader.withdrawals_count(@api_true)

    conn
    |> put_status(200)
    |> render(:polygon_zkevm_bridge_items_count, %{count: count})
  end
end
