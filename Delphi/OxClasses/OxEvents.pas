unit OxEvents;

interface

uses
  System.SysUtils,
  OxGenerics;

type
  TOxEventArgs<T: class> = class
  strict private
    FSender: T;
  public
    constructor Create; overload;
    constructor Create(ASender: T); overload;
    property Sender: T read FSender write FSender;
  end;

  TOxEventArgs = class(TOxEventArgs<TObject>);

  TOxEventProc<S: class; T: TOxEventArgs<S>> = procedure (EventArgs: T) of object;

  TOxEvent<S: class; T: TOxEventArgs<S>, constructor> = class
  strict private
    FList: TOxList<TOxEventProc<S, T>>;
    FOwner: S;
  public
    constructor Create(AOwner: S);
    destructor Destroy; override;
    procedure Add(AHandler: TOxEventProc<S, T>);
    procedure Remove(AHandler: TOxEventProc<S, T>);
    procedure Invoke(AEventArgs: T);
    procedure QuickInvoke;
  end;

  TOxEvent = class(TOxEvent<TObject, TOxEventArgs>);

  TOxSimpleObject = class
  strict private
    FOnChanged: TOxEvent;
  strict protected
    procedure InvokeChanged;
  public
    constructor Create;
    destructor Destroy; override;
    property OnChanged: TOxEvent read FOnChanged;
  end;

implementation

{ TEventErgs<T> }

constructor TOxEventArgs<T>.Create(ASender: T);
begin
  Create;
  FSender := ASender;
end;

{ TOxEvent<S, T> }

procedure TOxEvent<S, T>.Add(AHandler: TOxEventProc<S, T>);
begin
  FList.Add(AHandler);
end;

constructor TOxEvent<S, T>.Create(AOwner: S);
begin
  inherited Create;
  FOwner := AOwner;
  FList := TOxList<TOxEventProc<S, T>>.Create;
  FList.IgnoreDuplicates := True;
end;

destructor TOxEvent<S, T>.Destroy;
begin
  FreeAndNil(FList);
  inherited;
end;

procedure TOxEvent<S, T>.Invoke(AEventArgs: T);
var
  handler: TOxEventProc<S, T>;
begin
  for handler in FList do
    if Assigned(handler) then
      handler(AEventArgs);
end;

procedure TOxEvent<S, T>.Remove(AHandler: TOxEventProc<S, T>);
begin
  FList.Remove(AHandler);
end;

procedure TOxEvent<S, T>.QuickInvoke;
var
  eventArgs: T;
begin
  eventArgs := T.Create;

  try
    eventArgs.Sender := FOwner;
    Invoke(eventArgs);
  finally
    eventArgs.Free;
  end;
end;

constructor TOxEventArgs<T>.Create;
begin
  inherited;
end;

{ TOxSimpleObject }

constructor TOxSimpleObject.Create;
begin
  FOnChanged := TOxEvent.Create(Self);
end;

destructor TOxSimpleObject.Destroy;
begin
  FreeAndNil(FOnChanged);
  inherited;
end;

procedure TOxSimpleObject.InvokeChanged;
begin
  FOnChanged.QuickInvoke;
end;

end.
