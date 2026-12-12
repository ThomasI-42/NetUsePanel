unit NetUse.ArrayReorder;

interface

type
  TArrayReorder = class
  public
    class function CanMove<T>(const Items: TArray<T>; const FromIndex, ToIndex: Integer): Boolean; static;
    class function Move<T>(const Items: TArray<T>; const FromIndex, ToIndex: Integer): TArray<T>; static;
  end;

implementation

class function TArrayReorder.CanMove<T>(const Items: TArray<T>; const FromIndex, ToIndex: Integer): Boolean;
begin
  Result := (FromIndex <> ToIndex) and
            (FromIndex >= 0) and (FromIndex <= High(Items)) and
            (ToIndex >= 0) and (ToIndex <= High(Items));
end;

class function TArrayReorder.Move<T>(const Items: TArray<T>; const FromIndex, ToIndex: Integer): TArray<T>;
begin
  Result := Copy(Items);
  if not CanMove<T>(Items, FromIndex, ToIndex) then
    Exit;

  var Item := Result[FromIndex];
  Delete(Result, FromIndex, 1);
  Insert(Item, Result, ToIndex);
end;

end.
