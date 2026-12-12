unit NetUse.Drive.Config;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IniFiles,
  NetUse.Drive;

type
  ENetDriveConfigError = class(Exception);

  TNetDriveConfig = class
  private
    class function ReadDrive(const Ini: TMemIniFile; const Section: string): TNetDrive; static;
    class function ReadLetter(const Ini: TMemIniFile; const Section: string): Char; static;
    class function ReadRemotePath(const Ini: TMemIniFile; const Section: string): string; static;
    class function UniqueSectionName(const Drive: TNetDrive; const Taken: TArray<string>): string; static;
    class procedure WriteDrive(const Lines: TStrings; const Section: string; const Drive: TNetDrive); static;

  public
    class function Load(const FileName: string): TArray<TNetDrive>; static;
    class procedure Save(const FileName: string; const Drives: TArray<TNetDrive>); static;
    class function IsValidRemotePath(const Path: string): Boolean; static;
  end;

implementation

uses
  System.IOUtils,
  System.StrUtils;

const
  KeyGroup            = 'Group';
  KeyLetter           = 'Letter';
  KeyPath             = 'Path';
  KeyUser             = 'User';
  KeyCaption          = 'Caption';
  KeyConnectWithGroup = 'ConnectWithGroup';
  UncPrefix           = '\\';
  BackupExtension     = '.bak';
  FallbackGroupName   = 'Gruppe';
  HeaderLines: array[0..9] of string = (
    '; NetUsePanel - Netzlaufwerke',
    '; Jede Sektion ist ein Laufwerk. Reihenfolge in der Datei = Reihenfolge im Fenster.',
    ';   Group            = Gruppe (eine Karte pro Gruppe)',
    ';   Letter           = Laufwerksbuchstabe',
    ';   Path             = UNC-Pfad',
    ';   User             = Benutzer (wird im Anmeldedialog vorgeschlagen)',
    ';   Caption          = Beschriftung der Kachel',
    ';   ConnectWithGroup = 0 -> wird bei "Alle verbinden" ausgelassen',
    '; Passwoerter gehoeren NICHT hierher: sie liegen in der Windows-Anmeldeinformationsverwaltung.',
    '; Diese Datei wird von NetUsePanel ("Bearbeiten") geschrieben.');

class function TNetDriveConfig.Load(const FileName: string): TArray<TNetDrive>;
begin
  Result := [];
  if not TFile.Exists(FileName) then
    Exit;

  const Ini = TMemIniFile.Create(FileName, TEncoding.UTF8);
  try
    const Sections = TStringList.Create;
    try
      Ini.ReadSections(Sections);
      for var Section in Sections do
      begin
        Result := Result + [ReadDrive(Ini, Section)];
      end;
    finally
      Sections.Free;
    end;
  finally
    Ini.Free;
  end;
end;

class function TNetDriveConfig.ReadDrive(const Ini: TMemIniFile; const Section: string): TNetDrive;
begin
  Result.Group            := Ini.ReadString(Section, KeyGroup, Section).Trim;
  Result.Letter           := ReadLetter(Ini, Section);
  Result.RemotePath       := ReadRemotePath(Ini, Section);
  Result.UserName         := Ini.ReadString(Section, KeyUser, '').Trim;
  Result.Caption          := Ini.ReadString(Section, KeyCaption, Result.RemotePath).Trim;
  Result.ConnectWithGroup := Ini.ReadBool(Section, KeyConnectWithGroup, True);
end;

class function TNetDriveConfig.ReadLetter(const Ini: TMemIniFile; const Section: string): Char;
begin
  const Text = Ini.ReadString(Section, KeyLetter, '').Trim.ToUpper;
  if (Text.Length <> 1) or not CharInSet(Text[1], ['A'..'Z']) then
    raise ENetDriveConfigError.CreateFmt('Section [%s]: invalid drive letter "%s"', [Section, Text]);

  Result := Text[1];
end;

class function TNetDriveConfig.ReadRemotePath(const Ini: TMemIniFile; const Section: string): string;
begin
  Result := Ini.ReadString(Section, KeyPath, '').Trim;
  if not IsValidRemotePath(Result) then
    raise ENetDriveConfigError.CreateFmt('Section [%s]: path "%s" is not a UNC path', [Section, Result]);
end;

class function TNetDriveConfig.IsValidRemotePath(const Path: string): Boolean;
begin
  Result := Path.StartsWith(UncPrefix) and (Path.Length > UncPrefix.Length);
end;

class procedure TNetDriveConfig.Save(const FileName: string; const Drives: TArray<TNetDrive>);
begin
  if TFile.Exists(FileName) then
    TFile.Copy(FileName, FileName + BackupExtension, True);

  const Lines = TStringList.Create;
  try
    for var Line in HeaderLines do
    begin
      Lines.Add(Line);
    end;

    var Taken: TArray<string> := [];
    for var Drive in Drives do
    begin
      const Section = UniqueSectionName(Drive, Taken);
      Taken := Taken + [Section];
      WriteDrive(Lines, Section, Drive);
    end;

    Lines.SaveToFile(FileName, TEncoding.UTF8);
  finally
    Lines.Free;
  end;
end;

class function TNetDriveConfig.UniqueSectionName(const Drive: TNetDrive; const Taken: TArray<string>): string;
begin
  var Group := Drive.Group.Replace('[', '').Replace(']', '').Trim;
  if Group.IsEmpty then
    Group := FallbackGroupName;

  const Base = Format('%s.%s', [Group, Drive.Letter]);
  Result := Base;
  var Counter := 2;
  while MatchText(Result, Taken) do
  begin
    Result := Format('%s%d', [Base, Counter]);
    Inc(Counter);
  end;
end;

class procedure TNetDriveConfig.WriteDrive(const Lines: TStrings; const Section: string; const Drive: TNetDrive);
begin
  Lines.Add('');
  Lines.Add(Format('[%s]', [Section]));
  Lines.Add(Format('%s=%s', [KeyGroup, Drive.Group]));
  Lines.Add(Format('%s=%s', [KeyLetter, Drive.Letter]));
  Lines.Add(Format('%s=%s', [KeyPath, Drive.RemotePath]));
  Lines.Add(Format('%s=%s', [KeyUser, Drive.UserName]));
  Lines.Add(Format('%s=%s', [KeyCaption, Drive.Caption]));
  if not Drive.ConnectWithGroup then
    Lines.Add(Format('%s=0', [KeyConnectWithGroup]));
end;

end.
