unit NetUse.Connection;

interface

uses
  Winapi.Windows;

type
  TNetConnection = class
  private
    class function AddConnection(const LocalName, RemotePath: string): DWORD; static;
    class function KnownErrorText(const Code: DWORD): string; static;
    class function ExtendedErrorText: string; static;

  public
    class function Connect(const LocalName, RemotePath: string): DWORD; static;
    class function ConnectInteractive(const Owner: HWND; const LocalName, RemotePath, UserName: string): DWORD; static;
    class function Disconnect(const LocalName: string; const Force: Boolean): DWORD; static;
    class function ConnectedPath(const LocalName: string): string; static;
    class function RemoteDriveLetters: TArray<Char>; static;
    class function IsCredentialError(const Code: DWORD): Boolean; static;
    class function IsInUseError(const Code: DWORD): Boolean; static;
    class function ErrorText(const Code: DWORD): string; static;
  end;

implementation

uses
  System.SysUtils;

const
  ErrorBufferLength    = 512;
  ProviderBufferLength = 256;

class function TNetConnection.Connect(const LocalName, RemotePath: string): DWORD;
begin
  const CurrentPath = ConnectedPath(LocalName);
  if SameText(CurrentPath, RemotePath) then
    Exit(NO_ERROR);

  if not CurrentPath.IsEmpty then
    WNetCancelConnection2(PChar(LocalName), 0, True);

  Result := AddConnection(LocalName, RemotePath);
end;

class function TNetConnection.AddConnection(const LocalName, RemotePath: string): DWORD;
begin
  var Resource := Default(TNetResource);
  Resource.dwType       := RESOURCETYPE_DISK;
  Resource.lpLocalName  := PChar(LocalName);
  Resource.lpRemoteName := PChar(RemotePath);
  Result := WNetAddConnection2(Resource, nil, nil, 0);
end;

class function TNetConnection.ConnectInteractive(const Owner: HWND; const LocalName, RemotePath, UserName: string): DWORD;
begin
  var Resource := Default(TNetResource);
  Resource.dwType       := RESOURCETYPE_DISK;
  Resource.lpLocalName  := PChar(LocalName);
  Resource.lpRemoteName := PChar(RemotePath);

  var User: PChar := nil;
  if not UserName.IsEmpty then
    User := PChar(UserName);

  Result := WNetAddConnection3(Owner, Resource, nil, User, CONNECT_INTERACTIVE or CONNECT_PROMPT);
end;

class function TNetConnection.Disconnect(const LocalName: string; const Force: Boolean): DWORD;
begin
  Result := WNetCancelConnection2(PChar(LocalName), 0, Force);
end;

class function TNetConnection.ConnectedPath(const LocalName: string): string;
begin
  var BufferLength: DWORD := MAX_PATH;
  SetLength(Result, BufferLength);
  if WNetGetConnection(PChar(LocalName), PChar(Result), BufferLength) <> NO_ERROR then
    Exit('');

  Result := PChar(Result);
end;

class function TNetConnection.RemoteDriveLetters: TArray<Char>;
begin
  Result := [];
  for var Letter := 'A' to 'Z' do
  begin
    if not ConnectedPath(Format('%s:', [Letter])).IsEmpty then
      Result := Result + [Letter];
  end;
end;

class function TNetConnection.IsCredentialError(const Code: DWORD): Boolean;
begin
  case Code of
    ERROR_ACCESS_DENIED,
    ERROR_LOGON_FAILURE,
    ERROR_INVALID_PASSWORD,
    ERROR_BAD_USERNAME: Result := True;
  else
    Result := False;
  end;
end;

class function TNetConnection.IsInUseError(const Code: DWORD): Boolean;
begin
  Result := (Code = ERROR_OPEN_FILES) or (Code = ERROR_DEVICE_IN_USE);
end;

class function TNetConnection.ErrorText(const Code: DWORD): string;
begin
  if Code = ERROR_EXTENDED_ERROR then
    Exit(ExtendedErrorText);

  Result := Format('%s (Fehler %d)', [KnownErrorText(Code), Code]);
end;

class function TNetConnection.KnownErrorText(const Code: DWORD): string;
begin
  case Code of
    NO_ERROR                          : Result := 'OK';
    ERROR_BAD_NETPATH                 : Result := 'Netzwerkpfad nicht gefunden – Server nicht erreichbar?';
    ERROR_BAD_NET_NAME                : Result := 'Freigabe auf dem Server nicht gefunden';
    ERROR_ACCESS_DENIED               : Result := 'Zugriff verweigert';
    ERROR_LOGON_FAILURE               : Result := 'Anmeldung fehlgeschlagen – Benutzername oder Kennwort falsch';
    ERROR_INVALID_PASSWORD            : Result := 'Kennwort falsch';
    ERROR_BAD_USERNAME                : Result := 'Benutzername ungültig';
    ERROR_ALREADY_ASSIGNED            : Result := 'Laufwerksbuchstabe ist bereits belegt (lokales Laufwerk?)';
    ERROR_SESSION_CREDENTIAL_CONFLICT : Result := 'Zu diesem Server besteht schon eine Verbindung mit einem anderen Benutzer – zuerst die anderen Laufwerke dieses Servers trennen';
    ERROR_CANCELLED                   : Result := 'Anmeldung abgebrochen';
    ERROR_NO_NETWORK                  : Result := 'Kein Netzwerk vorhanden';
    ERROR_NETWORK_UNREACHABLE         : Result := 'Netzwerk nicht erreichbar';
    ERROR_SEM_TIMEOUT                 : Result := 'Zeitüberschreitung – Server antwortet nicht';
    ERROR_OPEN_FILES                  : Result := 'Es sind noch Dateien geöffnet';
    ERROR_DEVICE_IN_USE               : Result := 'Das Laufwerk wird noch verwendet';
    ERROR_NOT_CONNECTED               : Result := 'Laufwerk ist nicht verbunden';
  else
    Result := SysErrorMessage(Code);
  end;
end;

class function TNetConnection.ExtendedErrorText: string;
begin
  var ProviderError: DWORD := 0;
  var Description := StringOfChar(#0, ErrorBufferLength);
  var Provider    := StringOfChar(#0, ProviderBufferLength);
  if WNetGetLastError(ProviderError, PChar(Description), ErrorBufferLength, PChar(Provider), ProviderBufferLength) <> NO_ERROR then
    Exit('Unbekannter Netzwerkfehler');

  Result := Format('%s: %s (Fehler %d)', [PChar(Provider), PChar(Description), ProviderError]);
end;

end.
