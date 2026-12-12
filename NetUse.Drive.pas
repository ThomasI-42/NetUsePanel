unit NetUse.Drive;

{$SCOPEDENUMS ON}

interface

type
  TDriveState = (Disconnected, Connected, Occupied, Busy);

  TNetDrive = record
    Group: string;
    Letter: Char;
    RemotePath: string;
    UserName: string;
    Caption: string;
    ConnectWithGroup: Boolean;
    function LocalName: string;
  end;

implementation

uses
  System.SysUtils;

function TNetDrive.LocalName: string;
begin
  Result := Format('%s:', [Letter]);
end;

end.
