unit NetUse.Drive.Group;

interface

uses
  NetUse.Drive;

type
  TDriveGroup = record
    Name: string;
    Drives: TArray<TNetDrive>;

    class function Build(const Drives: TArray<TNetDrive>): TArray<TDriveGroup>; static;
    class function Flatten(const Groups: TArray<TDriveGroup>): TArray<TNetDrive>; static;
    class function IndexOf(const Groups: TArray<TDriveGroup>; const Name: string): Integer; static;
  end;

implementation

uses
  System.SysUtils;

class function TDriveGroup.Build(const Drives: TArray<TNetDrive>): TArray<TDriveGroup>;
begin
  Result := [];
  for var Drive in Drives do
  begin
    var Index := IndexOf(Result, Drive.Group);
    if Index < 0 then
    begin
      var Group := Default(TDriveGroup);
      Group.Name := Drive.Group;
      Result     := Result + [Group];
      Index      := High(Result);
    end;

    Result[Index].Drives := Result[Index].Drives + [Drive];
  end;
end;

class function TDriveGroup.Flatten(const Groups: TArray<TDriveGroup>): TArray<TNetDrive>;
begin
  Result := [];
  for var Group in Groups do
  begin
    for var Drive in Group.Drives do
    begin
      var Copy := Drive;
      Copy.Group := Group.Name;
      Result := Result + [Copy];
    end;
  end;
end;

class function TDriveGroup.IndexOf(const Groups: TArray<TDriveGroup>; const Name: string): Integer;
begin
  for var Index := 0 to High(Groups) do
  begin
    if SameText(Groups[Index].Name, Name) then
      Exit(Index);
  end;

  Result := -1;
end;

end.
