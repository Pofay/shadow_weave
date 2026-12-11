defmodule ShadowWeave.Handler do
  alias ShadowWeave.Conn

  @moduledoc """
  Handles HTTP requests.
  """

  alias ShadowWeave.OwlbearController
  alias ShadowWeave.Api.OwlbearController, as: ApiOwlbearController
  alias ShadowWeave.ShadowSight

  import ShadowWeave.Plugins, only: [rewrite_path: 1, log: 1, track: 1, emojify: 1]
  import ShadowWeave.Parser, only: [parse: 1]
  import ShadowWeave.FileHandler, only: [handle_file: 1]

  @pages_path Path.expand("pages", File.cwd!())

  @doc """
  Transforms the request into a response.
  """
  def handle_request(request) do
    request
    |> parse()
    |> rewrite_path()
    |> log()
    |> route()
    |> emojify()
    |> track()
    |> format_response()
  end

  # Purely academic..
  # def route(%{method: "GET", path: "/pages/" <> file} = conv) do
  #   {status, content} =
  #     Path.expand("../../pages", __DIR__)
  #     |> Path.join(file <> ".html")
  #     |> read_file()

  #   %{conv | resp_body: content, status: status}
  #

  def route(%Conn{method: "GET", path: "/shadowsight"} = conv) do
    parent = self()

    spawn(fn -> send(parent, {:result, ShadowSight.get_snapshot("eye-1")}) end)
    spawn(fn -> send(parent, {:result, ShadowSight.get_snapshot("eye-2")}) end)
    spawn(fn -> send(parent, {:result, ShadowSight.get_snapshot("eye-3")}) end)

    snapshot1 =
      receive do
        {:result, snapshot} -> snapshot
      end

    snapshot2 =
      receive do
        {:result, snapshot} -> snapshot
      end

    snapshot3 =
      receive do
        {:result, snapshot} -> snapshot
      end

    snapshots = [snapshot1, snapshot2, snapshot3]

    %{conv | status: 200, resp_body: inspect(snapshots)}
  end

  def route(%Conn{method: "GET", path: "/shadowfury"} = _conv) do
    raise "SHADOWFURY!"
  end

  def route(%Conn{method: "GET", path: "/sleep/" <> time} = conv) do
    time |> String.to_integer() |> :timer.sleep()

    %{conv | status: 200, resp_body: "THE OWLBEAR IS NOW AWAKE!"}
  end

  def route(%Conn{method: "GET", path: "/owlbears/new"} = conv) do
    {status, content} =
      @pages_path
      |> Path.join("form.html")
      |> handle_file()

    %{conv | resp_body: content, status: status}
  end

  def route(%Conn{method: "POST", path: "/owlbears"} = conv) do
    OwlbearController.create(conv, conv.params)
  end

  def route(%Conn{method: "GET", path: "/about"} = conv) do
    {status, content} =
      @pages_path
      |> Path.join("about.html")
      |> handle_file()

    %Conn{conv | resp_body: content, status: status}
  end

  def route(%Conn{method: "GET", path: "/wildthings"} = conv) do
    %Conn{conv | resp_body: "Owlbears, Beholders, Dragons", status: 200}
  end

  def route(%Conn{method: "GET", path: "/owlbears"} = conv) do
    OwlbearController.index(conv)
  end

  def route(%Conn{method: "GET", path: "/api/owlbears"} = conv) do
    ApiOwlbearController.index(conv)
  end

  def route(%Conn{method: "GET", path: "/owlbears/" <> id} = conv) do
    params = Map.put(conv.params, "id", id)
    OwlbearController.show(conv, params)
  end

  def route(%Conn{method: "DELETE", path: "/owlbears/" <> id} = conv) do
    params = Map.put(conv.params, "id", id)
    OwlbearController.delete(conv, params)
  end

  def route(%Conn{method: _method, path: path, status: _status} = conv) do
    %Conn{
      conv
      | resp_body: "Beware! You have entered Shar's Domain. 404 Error at #{path}",
        status: 404
    }
  end

  def format_response(%Conn{} = conv) do
    """
    HTTP/1.1 #{Conn.full_status(conv)}
    Content-Type: #{conv.resp_headers["Content-Type"]}
    Content-Length: #{byte_size(conv.resp_body)}

    #{conv.resp_body}
    """
  end
end

# request8 = """
# GET /owlbears/new HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*

# """

# request9 = """
# GET /pages/form HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*

# """

# request10 = """
# GET /pages/doesnotexist HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*

# """

# request11 = """
# POST /pages/owlbears HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*
# Content-Type: application/x-www-form-urlencoded
# Content-Length: 21

# name=Baloo&type=Silver
# """

# request12 = """
# POST /pages/owlbears HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*
# Content-Type: multipart/form-data
# Content-Length: 21

# name=Buckey&type=Brown
# """
