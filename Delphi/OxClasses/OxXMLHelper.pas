unit OxXMLHelper;

interface

uses
  SysUtils,
  Winapi.msxmlIntf,
  Xml.Win.msxmldom,
  System.Generics.Collections,
  Variants;

type
  TOxXMLHelper = class
  strict private
    const ROOT_ELEMENT_NAME = 'Data';
  strict private
    FDoc: IXMLDOMDocument;
    FRoot: IXMLDOMElement;
    procedure InitDoc;
    procedure SetXML(AXML: string);
    function GetXML: string;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Clear;
    procedure LoadFromFile(AFileName: string);
    procedure SaveToFile(AFileName: string);

    function Add(AParent: IXMLDOMNode; ANodeName: string): IXMLDOMNode;
    function AddText(AParent: IXMLDOMNode; ANodeName: string;
      AText: Variant): IXMLDOMNode;
    function Childs(AParentNode: IXMLDOMNode; AChildName: string): TList<IXMLDOMNode>;
    function NodeValue(ANode: IXMLDOMNode): string; overload;
    function NodeValue(AParentNode: IXMLDOMNode; ANodeName: string): string; overload;
    function SelectSingleNode(AParentNode: IXMLDOMNode; APath: string): IXMLDOMNode;

    property Doc: IXMLDOMDocument read FDoc;
    property Root: IXMLDOMElement read FRoot;
    property XML: string read GetXML write SetXML;
  end;

implementation

{ TResultHelper }

function TOxXMLHelper.Add(AParent: IXMLDOMNode;
  ANodeName: string): IXMLDOMNode;
begin
  Result := FDoc.createElement(ANodeName);

  if AParent = nil then
    AParent := FRoot;

  AParent.appendChild(Result);
end;

function TOxXMLHelper.AddText(AParent: IXMLDOMNode; ANodeName: string;
  AText: Variant): IXMLDOMNode;
begin
  Result := Add(AParent, ANodeName);
  Result.text := VarToStr(AText);
end;

constructor TOxXMLHelper.Create;
begin
  InitDoc;
end;

destructor TOxXMLHelper.Destroy;
begin
  FRoot := nil;
  FDoc := nil;
  inherited;
end;

function TOxXMLHelper.NodeValue(ANode: IXMLDOMNode): string;
begin
  Result := string.Empty;

  if Assigned(ANode) then
    Result := ANode.text;
end;

function TOxXMLHelper.Childs(AParentNode: IXMLDOMNode;
  AChildName: string): TList<IXMLDOMNode>;
var
  childs: IXMLDOMNodeList;
  i: integer;
begin
  Result := TList<IXMLDOMNode>.Create;
  childs := AParentNode.selectNodes('./'+AChildName);

  for i := 0 to childs.length - 1 do
    Result.Add(childs[i]);
end;

procedure TOxXMLHelper.Clear;
begin
  FDoc.load('<data/>');
end;

function TOxXMLHelper.NodeValue(AParentNode: IXMLDOMNode;
  ANodeName: string): string;
begin
  Result := NodeValue(AParentNode.selectSingleNode('./'+ANodeName));
end;

procedure TOxXMLHelper.InitDoc;
begin
  if FDoc <> nil then
    Exit;

  FDoc := MSXMLDOMDocumentFactory.CreateDOMDocument;
  FDoc.async := False;
  FRoot := FDoc.createElement(ROOT_ELEMENT_NAME);
  FDoc.documentElement := FRoot;
end;

procedure TOxXMLHelper.LoadFromFile(AFileName: string);
begin
  if not FileExists(AFileName) then
  begin
    Clear;
    Exit;
  end;

  if not FDoc.load(AFileName) then
    raise Exception.CreateFmt('XML loading error: %s', [FDoc.parseError.reason]);
end;

procedure TOxXMLHelper.SaveToFile(AFileName: string);
begin
  FDoc.save(AFileName);
end;

function TOxXMLHelper.SelectSingleNode(AParentNode: IXMLDOMNode;
  APath: string): IXMLDOMNode;
begin
  Result := AParentNode.selectSingleNode(APath);
end;

procedure TOxXMLHelper.SetXML(AXML: string);
const
  INVALID_XML = 'The XML has invalid structure.';
begin
  if AXML = string.Empty then
  begin
    Clear;
    Exit;
  end;

  if not FDoc.loadXML(AXML) or (FDoc.documentElement = nil) then
    raise Exception.Create(INVALID_XML);

  FRoot := FDoc.documentElement;
end;

function TOxXMLHelper.GetXML: string;
begin
  Result := FDoc.xml;
end;

end.
