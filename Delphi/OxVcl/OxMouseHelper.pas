unit OxMouseHelper;

interface

uses
  Windows,
  Vcl.Controls;

type
  TOxMouseHelper = class
  strict private
    const MOUSE_VIRTUAL_KEYS: array[TMouseButton] of Integer =
      (VK_LBUTTON, VK_RBUTTON, VK_MBUTTON);
  public
    class function IsDown(AButton: TMouseButton): Boolean;
  end;

implementation

{ TMouseHelper }

class function TOxMouseHelper.IsDown(AButton: TMouseButton): Boolean;
begin
  Result := (GetKeyState(MOUSE_VIRTUAL_KEYS[AButton]) and $80) <> 0;
end;

end.
