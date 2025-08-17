unit OxControls;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.Classes,
  System.SysUtils,
  System.Types,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Vcl.Imaging.pngimage,
  OxEvents;

type
  TOxPanel<T: class> = class(TPanel)
  strict private
    FLinked: T;
  public
    constructor Create(ALinked: T); reintroduce; overload;
    constructor Create; reintroduce; overload; virtual;
    procedure BeginUpdate;
    procedure EndUpdate;
    function Bottom: Integer;
    function Right: Integer;
    property Linked: T read FLinked write FLinked;
  end;

  TOxPanel = class(TOxPanel<TObject>);

  TOxButtonState = class(TOxSimpleObject)
  strict private
    FClickEnabled: Boolean;
    FDowned: Boolean;
    FPressed: Boolean;
    procedure SetClickEnabled(const Value: Boolean);
    procedure SetDowned(const Value: Boolean);
    procedure SetPressed(const Value: Boolean);
  public
    constructor Create;
    property ClickEnabled: Boolean read FClickEnabled write SetClickEnabled;
    property Downed: Boolean read FDowned write SetDowned;
    property Pressed: Boolean read FPressed write SetPressed;
  end;

  TOxButtonStyle = class(TOxSimpleObject)
  strict private
    FBorderColor: TColor;
    FBorderDownedColor: TColor;
    FBorderPressedColor: TColor;
    procedure SetBorderColor(const Value: TColor);
    procedure SetBorderDownedColor(const Value: TColor);
    procedure SetBorderPressedColor(const Value: TColor);
  public
    constructor Create;
    function GetBorderColor(AButtonState: TOxButtonState): TColor;
    property BorderColor: TColor read FBorderColor write SetBorderColor;
    property BorderDownedColor: TColor read FBorderDownedColor write SetBorderDownedColor;
    property BorderPressedColor: TColor read FBorderPressedColor write SetBorderPressedColor;
  end;

  TOxButton<T: class> = class(TOxPanel<T>)
  strict private
    FImage: TPngImage;
    FState: TOxButtonState;
    FStyle: TOxButtonStyle;
    procedure OnStateChangedHandler(AEventArgs: TOxEventArgs);
    procedure OnStyleChangedHandler(AEventArgs: TOxEventArgs);
    procedure SetClickEnabled(const Value: Boolean);
    procedure SetDowned(const Value: Boolean);
    function GetClickEnabled: Boolean;
    function GetDowned: Boolean;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure ClearImage(ARepaint: Boolean = True);
    procedure SetImage(AImage: TPngImage);
    function ImageEmpty: Boolean;
    property ClickEnabled: Boolean read GetClickEnabled write SetClickEnabled;
    property Downed: Boolean read GetDowned write SetDowned;
    property Style: TOxButtonStyle read FStyle;
  end;

  TOxButton = class(TOxButton<TObject>);

implementation

{ TOxPanel<T> }

constructor TOxPanel<T>.Create(ALinked: T);
begin
  Create;
  FLinked := ALinked;
end;

procedure TOxPanel<T>.BeginUpdate;
begin
  SendMessage(Handle, WM_SETREDRAW, 0, 0);
end;

function TOxPanel<T>.Bottom: Integer;
begin
  Result := Top + Height;
end;

constructor TOxPanel<T>.Create;
begin
  inherited Create(nil);
  DoubleBuffered := True;
  Caption := string.Empty;
  StyleElements := [];
end;

procedure TOxPanel<T>.EndUpdate;
begin
  SendMessage(Handle, WM_SETREDRAW, 1, 0);
  Invalidate;
end;

function TOxPanel<T>.Right: Integer;
begin
  Result := Left + Width;
end;

{ TOxButton<T> }

procedure TOxButton<T>.ClearImage(ARepaint: Boolean = True);
begin
  FImage.Assign(nil);

  if ARepaint then
    Invalidate;
end;

constructor TOxButton<T>.Create;
begin
  inherited;
  FState := TOxButtonState.Create;
  FState.OnChanged.Add(OnStateChangedHandler);
  FStyle := TOxButtonStyle.Create;
  FStyle.OnChanged.Add(OnStyleChangedHandler);
  FImage := TPngImage.Create;
  FImage.Empty;
end;

destructor TOxButton<T>.Destroy;
begin
  FreeAndNil(FState);
  FreeAndNil(FStyle);
  inherited;
end;

function TOxButton<T>.GetClickEnabled: Boolean;
begin
  Result := FState.ClickEnabled;
end;

function TOxButton<T>.GetDowned: Boolean;
begin
  Result := FState.Downed;
end;

function TOxButton<T>.ImageEmpty: Boolean;
begin
  Result := FImage.Empty;
end;

procedure TOxButton<T>.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;

  if ClickEnabled and
     (Button = TMouseButton.mbLeft) and
     not Downed then
    FState.Pressed := True;
end;

procedure TOxButton<T>.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;

  if ClickEnabled and
     (Button = TMouseButton.mbLeft) then
    FState.Pressed := False;
end;

procedure TOxButton<T>.OnStateChangedHandler(AEventArgs: TOxEventArgs);
begin
  Invalidate;
end;

procedure TOxButton<T>.OnStyleChangedHandler(AEventArgs: TOxEventArgs);
begin
  Invalidate;
end;

procedure TOxButton<T>.Paint;
begin
  inherited;
  Canvas.Pen.Color := FStyle.GetBorderColor(FState);
  Canvas.Rectangle(ClientRect);

  if not ImageEmpty then
    Canvas.Draw(
      (Width - FImage.Width) div 2,
      (Height - FImage.Height) div 2,
      FImage
    );
end;

procedure TOxButton<T>.SetImage(AImage: TPngImage);
begin
  FImage.Assign(AImage);
  Invalidate;
end;

procedure TOxButton<T>.SetClickEnabled(const Value: Boolean);
begin
  FState.ClickEnabled := Value;
end;

procedure TOxButton<T>.SetDowned(const Value: Boolean);
begin
  FState.Downed := Value;
end;

{ TOxButtonStyle }

constructor TOxButtonStyle.Create;
begin
  inherited Create;

  FBorderColor := clWebDarkGray;
  FBorderPressedColor := clBlack;
  FBorderDownedColor := clBtnFace;
end;

function TOxButtonStyle.GetBorderColor(AButtonState: TOxButtonState): TColor;
begin
  if AButtonState.Downed then
    Exit(FBorderDownedColor);

  if AButtonState.Pressed then
    Exit(FBorderPressedColor);

  Result := FBorderColor;
end;

procedure TOxButtonStyle.SetBorderColor(const Value: TColor);
begin
  if FBorderColor = Value then
    Exit;

  FBorderColor := Value;
  InvokeChanged;
end;

procedure TOxButtonStyle.SetBorderDownedColor(const Value: TColor);
begin
  if FBorderDownedColor = Value then
    Exit;

  FBorderDownedColor := Value;
  InvokeChanged;
end;

procedure TOxButtonStyle.SetBorderPressedColor(const Value: TColor);
begin
  if FBorderPressedColor = Value then
    Exit;

  FBorderPressedColor := Value;
  InvokeChanged;
end;

{ TOxButtonState }

constructor TOxButtonState.Create;
begin
  inherited Create;
  FClickEnabled := True;
  FDowned := False;
  FPressed := False;
end;


procedure TOxButtonState.SetClickEnabled(const Value: Boolean);
begin
  if FClickEnabled = Value then
    Exit;

  FClickEnabled := Value;
  InvokeChanged;
end;

procedure TOxButtonState.SetDowned(const Value: Boolean);
begin
  if FDowned = Value then
    Exit;

  FDowned := Value;

  if not FDowned and
     FPressed then
    FPressed := False
  else
    InvokeChanged;
end;

procedure TOxButtonState.SetPressed(const Value: Boolean);
begin
  if FPressed = Value then
    Exit;

  FPressed := Value;
  InvokeChanged;
end;

end.
