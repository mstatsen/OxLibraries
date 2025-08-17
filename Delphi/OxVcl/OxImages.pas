unit OxImages;

interface

uses
  Winapi.Windows,
  System.Classes,
  System.Generics.Collections,
  System.SysUtils,
  Vcl.Imaging.pngimage,
  Vcl.Graphics;

type
  TOxImages = class
  strict private
    FImages: TDictionary<string, TPngImage>;
  strict protected
    procedure LoadImages; virtual;
    class procedure Zoom(var APng: TPngImage; ANewSize: Integer);
    function ImageSize: Integer; virtual;
    function LoadImage(AResourceName: string): TPngImage;
  public
    constructor Create;
    destructor Destroy; override;
    function GetImage(AResourceName: string): TPngImage;
  end;

implementation

{ TOxImages }

constructor TOxImages.Create;
begin
  FImages := TDictionary<string, TPngImage>.Create;
  LoadImages;
end;

destructor TOxImages.Destroy;
begin
  FreeAndNil(FImages);
  inherited;
end;

function TOxImages.GetImage(AResourceName: string): TPngImage;
begin
  if not FImages.TryGetValue(AResourceName, Result) then
    Result := LoadImage(AResourceName);
end;

function TOxImages.ImageSize: Integer;
begin
  Result := 32;
end;

function TOxImages.LoadImage(AResourceName: string): TPngImage;
var
  stream: TResourceStream;
  bmp: TBitmap;
begin

  try
    stream := TResourceStream.Create(HInstance, AResourceName, RT_RCDATA);

    try
      Result := TPngImage.Create;
      Result.LoadFromStream(stream);
      Zoom(Result, ImageSize);
      FImages.Add(
        AResourceName,
        Result
      );
    finally
      stream.Free;
    end;
  except
    Result := nil;
  end;
end;

procedure TOxImages.LoadImages;
begin
// implement in descendants
end;

class procedure TOxImages.Zoom(var APng: TPngImage; ANewSize: Integer);
var
  zoomed: TPngImage;
  x, y: Integer;
  srcX, srcY: Integer;
begin
  zoomed := TPngImage.CreateBlank(
    APng.Header.ColorType,
    APng.Header.BitDepth,
    ANewSize,
    ANewSize
  );

  try
    SetStretchBltMode(zoomed.Canvas.Handle, HALFTONE);
    StretchBlt(
      zoomed.Canvas.Handle, 0, 0, ANewSize, ANewSize,
      APng.Canvas.Handle, 0, 0, APng.Width, APng.Height,
      SRCCOPY
    );

    if APng.TransparencyMode = ptmPartial then
    begin
      zoomed.CreateAlpha;

      for y := 0 to ANewSize - 1 do
      begin
        srcY := y * APng.Height div ANewSize;

        for x := 0 to ANewSize - 1 do
        begin
          srcX := x * APng.Width div ANewSize;
          zoomed.AlphaScanline[y]^[x] := APng.AlphaScanline[srcY]^[srcX];
        end;
      end;
    end;

    APng.Assign(zoomed);
  finally
    zoomed.Free;
  end;
end;

end.
