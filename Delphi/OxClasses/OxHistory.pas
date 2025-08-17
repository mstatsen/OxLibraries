unit OxHistory;

interface

uses
  System.Generics.Collections,
  System.SysUtils,
  Winapi.MSXMLIntf,
  OxGenerics,
  OxXMLHelper;

type
  IOxHistoryItem = interface
    procedure SaveToXML(ANode: IXMLDOMNode; AXMLHelper: TOxXMLHelper);
    procedure LoadFromXMl(ANode: IXMLDOMNode; AXMLHelper: TOxXMLHelper);
    function XMLName: string;
  end;

  TOxHistory<T: IOxHistoryItem, class, constructor> = class
  strict private
    FList: TOxObjectList<T>;
  strict protected
    procedure LoadAdditionalInfo(AXMLHelper: TOxXMLHelper); virtual;
    procedure SaveAdditionalInfo(AXMLHelper: TOxXmlHelper); virtual;
    procedure SetXML(AXML: string);
    function CanAdd(AItem: T): Boolean; virtual;
    function CanRemove(AItem: T): Boolean; virtual;
    function GetHistoryNode(AXMLHelper: TOxXmlHelper; ACreate: Boolean): IXMLDOMNode; virtual;
    function GetXML: string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Add(AItem: T);
    procedure LoadFromXML(AFileName: string);
    procedure SaveToXML(AFileName: string);
    procedure Remove(AItem: T);

    property List: TOxObjectList<T> read FList;
    property XML: string read GetXml write SetXML;
  end;

implementation

{ TOxHistory<T> }

procedure TOxHistory<T>.Add(AItem: T);
begin
  if CanAdd(AItem) then
    FList.Add(AItem);
end;

function TOxHistory<T>.CanAdd(AItem: T): Boolean;
begin
  Result := True;
end;

function TOxHistory<T>.CanRemove(AItem: T): Boolean;
begin
  Result := True;
end;

constructor TOxHistory<T>.Create;
begin
  inherited;
  FList := TOxObjectList<T>.Create;
end;

destructor TOxHistory<T>.Destroy;
begin
  FreeAndNil(FList);
  inherited;
end;

function TOxHistory<T>.GetHistoryNode(AXMLHelper: TOxXmlHelper; ACreate: Boolean): IXMLDOMNode;
begin
  Result := AXMLHelper.Root;
end;

function TOxHistory<T>.GetXML: string;
var
  xmlHelper: TOxXMLHelper;
  historyNode: IXMLDOMNode;
  item: T;
begin
  xmlHelper := TOxXMLHelper.Create;

  try
    SaveAdditionalInfo(xmlHelper);
    historyNode := GetHistoryNode(xmlHelper, True);

    for item in FList do
      item.SaveToXML(
        xmlHelper.Add(
          historyNode,
          item.XMLName
        ),
        xmlHelper
      );

    Result := xmlHelper.XML;
  finally
    xmlHelper.Free;
  end;
end;

procedure TOxHistory<T>.LoadAdditionalInfo(AXMLHelper: TOxXMLHelper);
begin
// Implement in descendants
end;

procedure TOxHistory<T>.SetXML(AXML: string);
var
  xmlHelper: TOxXMLHelper;
  historyNode: IXMLDOMNode;
  item: T;
  childIndex: Integer;
begin
  FList.Clear;
  xmlHelper := TOxXMLHelper.Create;

  try
    xmlHelper.XML := AXML;
    historyNode := GetHistoryNode(xmlHelper, False);

    if historyNode <> nil then
      for childIndex := 0 to historyNode.childNodes.length - 1 do
      begin
        item := T.Create;
        item.LoadFromXML(
          historyNode.childNodes[childIndex],
          xmlHelper
        );
        FList.Add(item);
      end;

    LoadAdditionalInfo(xmlHelper);
  finally
    xmlHelper.Free;
  end;
end;

procedure TOxHistory<T>.LoadFromXML(AFileName: string);
var
  xmlHelper: TOxXMLHelper;
begin
  xmlHelper :=TOxXMLHelper.Create;

  try
    xmlHelper.LoadFromFile(AFileName);
    SetXML(xmlHelper.XML);
  finally
    xmlHelper.Free;
  end;
end;

procedure TOxHistory<T>.Remove(AItem: T);
begin
  if CanRemove(AItem) then
    FList.Remove(AItem);
end;

procedure TOxHistory<T>.SaveToXML(AFileName: string);
var
  xmlHelper: TOxXMLHelper;
begin
  xmlHelper := TOxXMLHelper.Create;

  try
    xmlHelper.XML := GetXML;
    xmlHelper.SaveToFile(AFileName);
  finally
    xmlHelper.Free;
  end;
end;

procedure TOxHistory<T>.SaveAdditionalInfo(AXMLHelper: TOxXmlHelper);
begin
  // Implement in descendants
end;

end.
