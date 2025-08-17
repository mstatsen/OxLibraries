unit OxGenerics;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Generics.Collections;

type
  TOxPredicate<T> = reference to function(AItem: T): Boolean;
  TOxPredicate<K, V> = reference to function(AKey: K; AValue: V): Boolean;
  TOxMethod<T> = reference to procedure(AItem: T);
  TOxMethod<K, V> = reference to procedure(AKey: K; AValue: V);

  TOxList<T> = class(TList<T>)
  strict private
    FIgnoreDuplicates: Boolean;
    procedure SetIgnoreDuplicates(Value: Boolean);
  public
    procedure Add(AItem: T); reintroduce;
    property IgnoreDuplicates: Boolean read FIgnoreDuplicates write SetIgnoreDuplicates;
  end;

  TOxObjectList<T: class> = class(TObjectList<T>)
  public
    procedure Iterate(AMethod: TOxMethod<T>); overload;
    procedure Iterate(APredicate: TOxPredicate<T>; AMethod: TOxMethod<T>); overload;
    function Count: Integer; overload;
    function Count(APredicate: TOxPredicate<T>): Integer; overload;
    function Exists(APredicate: TOxPredicate<T>): Boolean;
    function Item(APredicate: TOxPredicate<T>): T;
    function ToString: string; override;
    function ToStringList: TStringList;
    function Where(APredicate: TOxPredicate<T>): TOxObjectList<T>;
  end;

  TOxDictionary<K, V: class> = class(TDictionary<K, V>)
  strict private
    FOwnsKeys: Boolean;
    FOwnsValues: Boolean;
  public
    constructor Create(AOwnsKeys: Boolean = False; AOwnsValues: Boolean = False);
    procedure Clear; reintroduce;
    procedure Iterate(AMethod: TOxMethod<K, V>); overload;
    procedure Iterate(APredicate: TOxPredicate<K, V>; AMethod: TOxMethod<K, V>); overload;
    procedure IterateKeys(AMethod: TOxMethod<K>); overload;
    procedure IterateKeys(APredicate: TOxPredicate<K, V>; AMethod: TOxMethod<K>); overload;
    procedure IterateValues(AMethod: TOxMethod<V>); overload;
    procedure IterateValues(APredicate: TOxPredicate<K, V>; AMethod: TOxMethod<V>); overload;
    procedure SetValue(APredicate: TOxPredicate<K>; AValue: V);
    function Count: Integer; overload;
    function Count(APredicate: TOxPredicate<K, V>): Integer; overload;
    function Exists(APredicate: TOxPredicate<K, V>): Boolean;
    function First: TPair<K, V>; overload;
    function First(APredicate: TOxPredicate<K>): TPair<K, V>; overload;
    function First(APredicate: TOxPredicate<K, V>): TPair<K, V>; overload;
    function GetKey(APredicate: TOxPredicate<K>): K;
    function Key(APredicate: TOxPredicate<K>): K; overload;
    function Key(APredicate: TOxPredicate<K, V>): K; overload;
    function KeysWhere(APredicate: TOxPredicate<K, V>): TOxObjectList<K>;
    function Value(APredicate: TOxPredicate<K>): V; overload;
    function Value(APredicate: TOxPredicate<K, V>): V; overload;
    function ValuesWhere(APredicate: TOxPredicate<K, V>): TOxObjectList<V>;
    function Where(APredicate: TOxPredicate<K>): TOxDictionary<K, V>; overload;
    function Where(APredicate: TOxPredicate<K, V>): TOxDictionary<K, V>; overload;
  end;


implementation

{ TOxList<T> }

function TOxObjectList<T>.Count(APredicate: TOxPredicate<T>): Integer;
var
  found: TOxObjectList<T>;
begin
  found := Where(APredicate);

  try
    Result := found.Count;
  finally
    found.Free;
  end;
end;

function TOxObjectList<T>.Exists(APredicate: TOxPredicate<T>): Boolean;
begin
  Result := Count(APredicate) > 0;
end;

function TOxObjectList<T>.Item(APredicate: TOxPredicate<T>): T;
var
  list: TOxObjectList<T>;
begin
  list := where(APredicate);

  try
    if list.Count > 0 then
      Exit(list.First);

    Result := nil;
  finally
    list.Free;
  end;
end;

procedure TOxObjectList<T>.Iterate(APredicate: TOxPredicate<T>;
  AMethod: TOxMethod<T>);
var
  found: TOxObjectList<T>;
begin
  found := Where(APredicate);

  try
    found.Iterate(AMethod);
  finally
    found.Free;
  end;
end;

function TOxObjectList<T>.ToString: string;
var
  stringList: TStringList;
begin
  stringList := ToStringList;

  try
    stringList.LineBreak := #10#13;
    Result := stringList.Text;
  finally
    stringList.Free;
  end;
end;

function TOxObjectList<T>.ToStringList: TStringList;
var
  item: T;
begin
  Result := TStringList.Create;

  for item in Self do
    Result.Add(item.ToString);
end;

procedure TOxObjectList<T>.Iterate(AMethod: TOxMethod<T>);
var
  item: T;
begin
  for item in Self do
    AMethod(item);
end;

function TOxObjectList<T>.Count: Integer;
begin
  Result := inherited Count;
end;

function TOxObjectList<T>.Where(APredicate: TOxPredicate<T>): TOxObjectList<T>;
var
  item: T;
begin
  Result := TOxObjectList<T>.Create(False);

  for item in Self do
    if APredicate(item) then
      Result.Add(item);
end;

{ TOxList<T> }

procedure TOxList<T>.Add(AItem: T);
begin
  if not Contains(AItem) then
    inherited Add(AItem);
end;

procedure TOxList<T>.SetIgnoreDuplicates(Value: Boolean);
begin
  FIgnoreDuplicates := Value;

  if FIgnoreDuplicates and
     (Count > 1) then
  begin

  end;
end;

{ TOxDictionary<K, V> }

procedure TOxDictionary<K, V>.Clear;
var
  key: K;
  value: V;
begin
  if FOwnsKeys then
    for key in Keys do
      FreeAndNil(key);

  if FOwnsValues then
    for value in Values do
      FreeAndNil(value);

  inherited Clear;
end;

function TOxDictionary<K, V>.Count(APredicate: TOxPredicate<K, V>): Integer;
var
  found: TOxObjectList<K>;
begin
  found := KeysWhere(APredicate);

  try
    Result := found.Count;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.Count: Integer;
begin
  Result := inherited Count;
end;

constructor TOxDictionary<K, V>.Create(AOwnsKeys, AOwnsValues: Boolean);
begin
  inherited Create;
  FOwnsKeys := AOwnsKeys;
  FOwnsValues := AOwnsValues;
end;

function TOxDictionary<K, V>.Exists(APredicate: TOxPredicate<K, V>): Boolean;
var
  item: TPair<K, V>;
begin
  for item in Self do
    if APredicate(item.Key, item.Value) then
      Exit(True);

  Result := False;
end;

function TOxDictionary<K, V>.First(APredicate: TOxPredicate<K, V>): TPair<K, V>;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Result := found.First;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.First(APredicate: TOxPredicate<K>): TPair<K, V>;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Result := found.First;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.First: TPair<K, V>;
var
  item: TPair<K, V>;
begin
  for item in Self do
    Exit(item);
end;

function TOxDictionary<K, V>.GetKey(APredicate: TOxPredicate<K>): K;
var
  key: K;
begin
  for key in Keys do
    if APredicate(key) then
      Exit(key);

  Result := nil;
end;

procedure TOxDictionary<K, V>.Iterate(AMethod: TOxMethod<K, V>);
var
  item: TPair<K, V>;
begin
  for item in Self do
    AMethod(item.Key, item.Value);
end;

procedure TOxDictionary<K, V>.IterateKeys(AMethod: TOxMethod<K>);
var
  key: K;
begin
  for key in Keys do
    AMethod(key);
end;

procedure TOxDictionary<K, V>.IterateValues(AMethod: TOxMethod<V>);
var
  value: V;
begin
  for value in Values do
    AMethod(value);
end;

function TOxDictionary<K, V>.Key(APredicate: TOxPredicate<K, V>): K;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Exit(found.First.Key);

    Result := nil;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.Key(APredicate: TOxPredicate<K>): K;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Exit(found.First.Key);

    Result := nil;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.KeysWhere(APredicate: TOxPredicate<K, V>): TOxObjectList<K>;
var
  item: TPair<K, V>;
begin
  Result := TOxObjectList<K>.Create(False);

  for item in Self do
    if APredicate(item.Key, item.Value) then
      Result.Add(item.Key);
end;

procedure TOxDictionary<K, V>.SetValue(APredicate: TOxPredicate<K>;
  AValue: V);
var
  key: K;
begin
  key := GetKey(APredicate);

  if not Assigned(key) then
    Exit;

  Self[key] := AValue;
end;

function TOxDictionary<K, V>.Value(APredicate: TOxPredicate<K, V>): V;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Exit(found.First.Value);

    Result := nil;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.ValuesWhere(
  APredicate: TOxPredicate<K, V>): TOxObjectList<V>;
var
  item: TPair<K, V>;
begin
  Result := TOxObjectList<V>.Create(False);

  for item in Self do
    if APredicate(item.Key, item.Value) then
      Result.Add(item.Value);
end;

function TOxDictionary<K, V>.Where(
  APredicate: TOxPredicate<K>): TOxDictionary<K, V>;
var
  item: TPair<K, V>;
begin
  Result := TOxDictionary<K, V>.Create;

  for item in Self do
    if APredicate(item.Key) then
      Result.Add(item.Key, item.Value);
end;

function TOxDictionary<K, V>.Value(APredicate: TOxPredicate<K>): V;
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    if found.Count > 0 then
      Exit(found.First.Value);

    Result := nil;
  finally
    found.Free;
  end;
end;

function TOxDictionary<K, V>.Where(
  APredicate: TOxPredicate<K, V>): TOxDictionary<K, V>;
var
  item: TPair<K, V>;
begin
  Result := TOxDictionary<K, V>.Create;

  for item in Self do
    if APredicate(item.Key, item.Value) then
      Result.Add(item.Key, item.Value);
end;

procedure TOxDictionary<K, V>.Iterate(APredicate: TOxPredicate<K, V>;
  AMethod: TOxMethod<K, V>);
var
  found: TOxDictionary<K, V>;
begin
  found := Where(APredicate);

  try
    found.Iterate(AMethod);
  finally
    found.Free;
  end;
end;

procedure TOxDictionary<K, V>.IterateKeys(APredicate: TOxPredicate<K, V>;
  AMethod: TOxMethod<K>);
var
  found: TOxObjectList<K>;
begin
  found := KeysWhere(APredicate);

  try
    found.Iterate(AMethod);
  finally
    found.Free;
  end;
end;

procedure TOxDictionary<K, V>.IterateValues(APredicate: TOxPredicate<K, V>;
  AMethod: TOxMethod<V>);
var
  found: TOxObjectList<V>;
begin
  found := ValuesWhere(APredicate);

  try
    found.Iterate(AMethod);
  finally
    found.Free;
  end;
end;

end.
