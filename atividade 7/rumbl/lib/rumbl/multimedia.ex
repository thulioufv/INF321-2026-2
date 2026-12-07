defmodule Rumbl.Multimedia do
  @moduledoc """
  The Multimedia context.
  """
  alias Rumbl.Multimedia.Video

  def list_videos do
    [
      %Video{id: "1", title: "Grand Theft Auto VI Trailer 1", url: "https://www.youtube.com/watch?v=QdBZY2fkU-0"},
      %Video{id: "2", title: "Grand Theft Auto VI Trailer 2", url: "https://www.youtube.com/watch?v=VQRLujxTm3c"},
      %Video{id: "3", title: "Grand Theft Auto VI Launch Trailer", url: "https://www.youtube.com/watch?v=rz1B4B2yBZY"},
      %Video{id: "4", title: "Grand Theft Auto VI: Out Now", url: "https://www.youtube.com/watch?v=_yl5ELcmugI"}
    ]
  end

  def get_video(id) do
    Enum.find(list_videos(), fn video -> video.id == id end)
  end
end
