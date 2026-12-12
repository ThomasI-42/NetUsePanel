unit NetUsePanel.Config.Editor.Form;

{$SCOPEDENUMS ON}

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Types,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  NetUse.Drive,
  NetUse.Drive.Group,
  NetUsePanel.Ui.Card,
  NetUsePanel.Ui.FluentButton;

type
  TPanel = class(TCardPanel);
  TButton = class(TFluentButton);

  TFormDriveEditor = class(TForm)
    PanelGroups: TPanel;
    ButtonGroupUp: TButton;
    ButtonGroupDown: TButton;
    ListGroups: TListBox;
    FlowGroupActions: TFlowPanel;
    ButtonGroupAdd: TButton;
    ButtonGroupRename: TButton;
    ButtonGroupDelete: TButton;
    PanelDrives: TPanel;
    ButtonDriveUp: TButton;
    ButtonDriveDown: TButton;
    ListDrives: TListBox;
    FlowDriveActions: TFlowPanel;
    ButtonDriveAdd: TButton;
    ButtonDriveDuplicate: TButton;
    ButtonDriveDelete: TButton;
    PanelDetails: TPanel;
    LabelLetter: TLabel;
    ComboLetter: TComboBox;
    LabelPath: TLabel;
    EditPath: TEdit;
    LabelUser: TLabel;
    EditUser: TEdit;
    LabelCaption: TLabel;
    EditCaption: TEdit;
    LabelGroup: TLabel;
    ComboGroup: TComboBox;
    CheckConnectWithGroup: TCheckBox;
    LabelPasswordInfo: TLabel;
    ButtonOpenIni: TButton;
    ButtonCancel: TButton;
    ButtonSave: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ListGroupsClick(Sender: TObject);
    procedure ListDrivesClick(Sender: TObject);
    procedure ListMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ListGroupsDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure ListGroupsDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ListDrivesDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure ListDrivesDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ListGroupsDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure ListDrivesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure ButtonGroupUpClick(Sender: TObject);
    procedure ButtonGroupDownClick(Sender: TObject);
    procedure ButtonGroupAddClick(Sender: TObject);
    procedure ButtonGroupRenameClick(Sender: TObject);
    procedure ButtonGroupDeleteClick(Sender: TObject);
    procedure ButtonDriveUpClick(Sender: TObject);
    procedure ButtonDriveDownClick(Sender: TObject);
    procedure ButtonDriveAddClick(Sender: TObject);
    procedure ButtonDriveDuplicateClick(Sender: TObject);
    procedure ButtonDriveDeleteClick(Sender: TObject);
    procedure DetailChanged(Sender: TObject);
    procedure ComboGroupChange(Sender: TObject);
    procedure ButtonOpenIniClick(Sender: TObject);
    procedure ButtonSaveClick(Sender: TObject);
  private
    FFileName: string;
    FGroups: TArray<TDriveGroup>;
    FUpdating: Boolean;

    procedure LoadDrives;
    procedure FillGroupList(const SelectIndex: Integer);
    procedure FillDriveList(const SelectIndex: Integer);
    procedure FillGroupCombo;
    procedure ShowDetails;
    procedure UpdateActionStates;
    function SelectedGroup: Integer;
    function SelectedDrive: Integer;
    function HasSelectedDrive: Boolean;
    function TargetIndex(const ListBox: TListBox; const X, Y: Integer): Integer;
    procedure MoveGroup(const FromIndex, ToIndex: Integer);
    procedure MoveDrive(const FromIndex, ToIndex: Integer);
    procedure MoveDriveToGroup(const FromGroup, DriveIndex, ToGroup: Integer);
    function AskGroupName(const Title, Value: string; const IgnoreIndex: Integer; out Name: string): Boolean;
    function FirstFreeLetter: Char;
    function IsValid: Boolean;
    procedure ShowSaveError(const Reason: string);
    procedure SelectInvalidDrive(const GroupIndex, DriveIndex: Integer; const Message: string; const Control: TWinControl);
    function ConfirmEmptyGroups: Boolean;
    procedure DrawListItemBackground(const ListBox: TListBox; const Bounds: TRect; const State: TOwnerDrawState);
    procedure FinishListItem(const ListBox: TListBox; const Bounds: TRect; const State: TOwnerDrawState);

  public
    class function Execute(const Owner: TComponent; const FileName: string): Boolean; static;
  end;

implementation

{$R *.dfm}

uses
  Winapi.ShellAPI,
  System.UITypes,
  System.Math,
  Vcl.Graphics,
  Vcl.Dialogs,
  NetUse.ArrayReorder,
  NetUse.Drive.Config,
  NetUsePanel.Ui.Theme;

const
  ItemRadius       = 4;
  ItemInset        = 2;
  ItemTextLeft     = 14;
  ItemTextRight    = 10;
  PillWidth        = 3;
  PillHeight       = 16;
  ItemFontSize     = 10;
  ItemSmallSize    = 8;
  DefaultCaption   = 'Neues Laufwerk';
  CopySuffix       = ' (Kopie)';
  DefaultGroupName = 'Netzlaufwerke';
  FirstDriveLetter = 'D';

class function TFormDriveEditor.Execute(const Owner: TComponent; const FileName: string): Boolean;
begin
  const Editor = TFormDriveEditor.Create(Owner);
  try
    Editor.FFileName := FileName;
    Editor.LoadDrives;
    Result := (Editor.ShowModal = mrOk);
  finally
    Editor.Free;
  end;
end;

procedure TFormDriveEditor.FormCreate(Sender: TObject);
begin
  ButtonSave.Accent := True;
  ComboLetter.Items.BeginUpdate;
  try
    for var Letter := 'A' to 'Z' do
    begin
      ComboLetter.Items.Add(Format('%s:', [Letter]));
    end;
  finally
    ComboLetter.Items.EndUpdate;
  end;
end;

procedure TFormDriveEditor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

procedure TFormDriveEditor.LoadDrives;
begin
  FGroups := TDriveGroup.Build(TNetDriveConfig.Load(FFileName));
  FillGroupList(0);
end;

procedure TFormDriveEditor.FillGroupList(const SelectIndex: Integer);
begin
  ListGroups.Items.BeginUpdate;
  try
    ListGroups.Items.Clear;
    for var Group in FGroups do
    begin
      ListGroups.Items.Add(Group.Name);
    end;
  finally
    ListGroups.Items.EndUpdate;
  end;

  if Length(FGroups) > 0 then
    ListGroups.ItemIndex := EnsureRange(SelectIndex, 0, High(FGroups));

  FillGroupCombo;
  FillDriveList(0);
end;

procedure TFormDriveEditor.FillDriveList(const SelectIndex: Integer);
begin
  ListDrives.Items.BeginUpdate;
  try
    ListDrives.Items.Clear;
    if SelectedGroup >= 0 then
    begin
      for var Drive in FGroups[SelectedGroup].Drives do
      begin
        ListDrives.Items.Add(Drive.LocalName);
      end;
    end;
  finally
    ListDrives.Items.EndUpdate;
  end;

  if ListDrives.Count > 0 then
    ListDrives.ItemIndex := EnsureRange(SelectIndex, 0, ListDrives.Count - 1);

  ListGroups.Invalidate;
  ShowDetails;
end;

procedure TFormDriveEditor.FillGroupCombo;
begin
  ComboGroup.Items.BeginUpdate;
  try
    ComboGroup.Items.Clear;
    for var Group in FGroups do
    begin
      ComboGroup.Items.Add(Group.Name);
    end;
  finally
    ComboGroup.Items.EndUpdate;
  end;
end;

procedure TFormDriveEditor.ShowDetails;
begin
  FUpdating := True;
  try
    if HasSelectedDrive then
    begin
      const Drive = FGroups[SelectedGroup].Drives[SelectedDrive];
      ComboLetter.ItemIndex         := Ord(Drive.Letter) - Ord('A');
      EditPath.Text                 := Drive.RemotePath;
      EditUser.Text                 := Drive.UserName;
      EditCaption.Text              := Drive.Caption;
      ComboGroup.ItemIndex          := SelectedGroup;
      CheckConnectWithGroup.Checked := Drive.ConnectWithGroup;
    end
    else
    begin
      ComboLetter.ItemIndex         := -1;
      EditPath.Text                 := '';
      EditUser.Text                 := '';
      EditCaption.Text              := '';
      ComboGroup.ItemIndex          := -1;
      CheckConnectWithGroup.Checked := False;
    end;
  finally
    FUpdating := False;
  end;

  UpdateActionStates;
end;

procedure TFormDriveEditor.UpdateActionStates;
begin
  const GroupSelected = (SelectedGroup >= 0);
  const DriveSelected = HasSelectedDrive;

  ButtonGroupRename.Enabled := GroupSelected;
  ButtonGroupDelete.Enabled := GroupSelected;
  ButtonGroupUp.Enabled     := (SelectedGroup > 0);
  ButtonGroupDown.Enabled   := GroupSelected and (SelectedGroup < High(FGroups));

  ButtonDriveAdd.Enabled       := True;
  ButtonDriveDuplicate.Enabled := DriveSelected;
  ButtonDriveDelete.Enabled    := DriveSelected;
  ButtonDriveUp.Enabled        := DriveSelected and (SelectedDrive > 0);
  ButtonDriveDown.Enabled      := DriveSelected and (SelectedDrive < ListDrives.Count - 1);

  var DetailControls: TArray<TControl> := [ComboLetter, EditPath, EditUser, EditCaption, ComboGroup, CheckConnectWithGroup];
  for var Control in DetailControls do
  begin
    Control.Enabled := DriveSelected;
  end;
end;

function TFormDriveEditor.SelectedGroup: Integer;
begin
  Result := ListGroups.ItemIndex;
end;

function TFormDriveEditor.SelectedDrive: Integer;
begin
  Result := ListDrives.ItemIndex;
end;

function TFormDriveEditor.HasSelectedDrive: Boolean;
begin
  Result := (SelectedGroup >= 0) and (SelectedDrive >= 0) and (SelectedDrive <= High(FGroups[SelectedGroup].Drives));
end;

procedure TFormDriveEditor.ListGroupsClick(Sender: TObject);
begin
  FillDriveList(0);
end;

procedure TFormDriveEditor.ListDrivesClick(Sender: TObject);
begin
  ShowDetails;
end;

procedure TFormDriveEditor.ListMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  const ListBox = Sender as TListBox;
  if (Button = TMouseButton.mbLeft) and (ListBox.ItemAtPos(Point(X, Y), True) >= 0) then
    ListBox.BeginDrag(False, Mouse.DragThreshold);
end;

function TFormDriveEditor.TargetIndex(const ListBox: TListBox; const X, Y: Integer): Integer;
begin
  Result := ListBox.ItemAtPos(Point(X, Y), True);
  if Result < 0 then
    Result := ListBox.Count - 1;
end;

procedure TFormDriveEditor.ListGroupsDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept := (Source = ListGroups) or ((Source = ListDrives) and HasSelectedDrive);
end;

procedure TFormDriveEditor.ListGroupsDragDrop(Sender, Source: TObject; X, Y: Integer);
begin
  const Target = TargetIndex(ListGroups, X, Y);
  if Source = ListGroups then
    MoveGroup(SelectedGroup, Target)
  else
    MoveDriveToGroup(SelectedGroup, SelectedDrive, Target);
end;

procedure TFormDriveEditor.ListDrivesDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept := (Source = ListDrives);
end;

procedure TFormDriveEditor.ListDrivesDragDrop(Sender, Source: TObject; X, Y: Integer);
begin
  MoveDrive(SelectedDrive, TargetIndex(ListDrives, X, Y));
end;

procedure TFormDriveEditor.MoveGroup(const FromIndex, ToIndex: Integer);
begin
  if not TArrayReorder.CanMove<TDriveGroup>(FGroups, FromIndex, ToIndex) then
    Exit;

  FGroups := TArrayReorder.Move<TDriveGroup>(FGroups, FromIndex, ToIndex);
  FillGroupList(ToIndex);
end;

procedure TFormDriveEditor.MoveDrive(const FromIndex, ToIndex: Integer);
begin
  const Group = SelectedGroup;
  if (Group < 0) or not TArrayReorder.CanMove<TNetDrive>(FGroups[Group].Drives, FromIndex, ToIndex) then
    Exit;

  FGroups[Group].Drives := TArrayReorder.Move<TNetDrive>(FGroups[Group].Drives, FromIndex, ToIndex);
  FillDriveList(ToIndex);
end;

procedure TFormDriveEditor.MoveDriveToGroup(const FromGroup, DriveIndex, ToGroup: Integer);
begin
  if (FromGroup = ToGroup) or (FromGroup < 0) or (ToGroup < 0) or (ToGroup > High(FGroups)) then
    Exit;

  if (DriveIndex < 0) or (DriveIndex > High(FGroups[FromGroup].Drives)) then
    Exit;

  const Drive = FGroups[FromGroup].Drives[DriveIndex];
  Delete(FGroups[FromGroup].Drives, DriveIndex, 1);
  FGroups[ToGroup].Drives := FGroups[ToGroup].Drives + [Drive];

  ListGroups.ItemIndex := ToGroup;
  FillDriveList(High(FGroups[ToGroup].Drives));
end;

procedure TFormDriveEditor.ButtonGroupUpClick(Sender: TObject);
begin
  MoveGroup(SelectedGroup, SelectedGroup - 1);
end;

procedure TFormDriveEditor.ButtonGroupDownClick(Sender: TObject);
begin
  MoveGroup(SelectedGroup, SelectedGroup + 1);
end;

procedure TFormDriveEditor.ButtonGroupAddClick(Sender: TObject);
begin
  var Name: string;
  if not AskGroupName('Neue Gruppe', '', -1, Name) then
    Exit;

  var Group := Default(TDriveGroup);
  Group.Name := Name;
  FGroups    := FGroups + [Group];
  FillGroupList(High(FGroups));
end;

procedure TFormDriveEditor.ButtonGroupRenameClick(Sender: TObject);
begin
  const Index = SelectedGroup;
  if Index < 0 then
    Exit;

  var Name: string;
  if not AskGroupName('Gruppe umbenennen', FGroups[Index].Name, Index, Name) then
    Exit;

  FGroups[Index].Name := Name;
  FillGroupList(Index);
end;

procedure TFormDriveEditor.ButtonGroupDeleteClick(Sender: TObject);
begin
  const Index = SelectedGroup;
  if Index < 0 then
    Exit;

  const Count = Length(FGroups[Index].Drives);
  if Count > 0 then
  begin
    const Question = Format('Gruppe "%s" mit %d Laufwerk(en) löschen?', [FGroups[Index].Name, Count]);
    if MessageDlg(Question, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) <> mrYes then
      Exit;
  end;

  Delete(FGroups, Index, 1);
  FillGroupList(Index);
end;

function TFormDriveEditor.AskGroupName(const Title, Value: string; const IgnoreIndex: Integer; out Name: string): Boolean;
begin
  Name := Value;
  if not InputQuery(Title, 'Name der Gruppe:', Name) then
    Exit(False);

  Name := Name.Trim;
  if Name.IsEmpty then
  begin
    MessageDlg('Der Gruppenname darf nicht leer sein.', TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
    Exit(False);
  end;

  const Existing = TDriveGroup.IndexOf(FGroups, Name);
  if (Existing >= 0) and (Existing <> IgnoreIndex) then
  begin
    MessageDlg(Format('Die Gruppe "%s" gibt es bereits.', [Name]), TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
    Exit(False);
  end;

  Result := True;
end;

procedure TFormDriveEditor.ButtonDriveUpClick(Sender: TObject);
begin
  MoveDrive(SelectedDrive, SelectedDrive - 1);
end;

procedure TFormDriveEditor.ButtonDriveDownClick(Sender: TObject);
begin
  MoveDrive(SelectedDrive, SelectedDrive + 1);
end;

procedure TFormDriveEditor.ButtonDriveAddClick(Sender: TObject);
begin
  if Length(FGroups) = 0 then
  begin
    var DefaultGroup := Default(TDriveGroup);
    DefaultGroup.Name := DefaultGroupName;
    FGroups := [DefaultGroup];
    FillGroupList(0);
  end;

  const Group = SelectedGroup;
  if Group < 0 then
    Exit;

  var Drive := Default(TNetDrive);
  Drive.Group            := FGroups[Group].Name;
  Drive.Letter           := FirstFreeLetter;
  Drive.Caption          := DefaultCaption;
  Drive.ConnectWithGroup := True;
  FGroups[Group].Drives  := FGroups[Group].Drives + [Drive];

  FillDriveList(High(FGroups[Group].Drives));
  EditPath.SetFocus;
end;

procedure TFormDriveEditor.ButtonDriveDuplicateClick(Sender: TObject);
begin
  if not HasSelectedDrive then
    Exit;

  const Group = SelectedGroup;
  const Index = SelectedDrive;
  var Drive   := FGroups[Group].Drives[Index];
  Drive.Caption := Drive.Caption + CopySuffix;
  Insert(Drive, FGroups[Group].Drives, Index + 1);
  FillDriveList(Index + 1);
end;

procedure TFormDriveEditor.ButtonDriveDeleteClick(Sender: TObject);
begin
  if not HasSelectedDrive then
    Exit;

  const Group = SelectedGroup;
  const Index = SelectedDrive;
  const Drive = FGroups[Group].Drives[Index];
  const Question = Format('Laufwerk %s (%s) löschen?', [Drive.LocalName, Drive.Caption]);
  if MessageDlg(Question, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) <> mrYes then
    Exit;

  Delete(FGroups[Group].Drives, Index, 1);
  FillDriveList(Index);
end;

function TFormDriveEditor.FirstFreeLetter: Char;
begin
  for var Letter := FirstDriveLetter to 'Z' do
  begin
    var Used := False;
    for var Drive in TDriveGroup.Flatten(FGroups) do
    begin
      Used := Used or (Drive.Letter = Letter);
    end;

    if not Used then
      Exit(Letter);
  end;

  Result := 'Z';
end;

procedure TFormDriveEditor.DetailChanged(Sender: TObject);
begin
  if FUpdating or not HasSelectedDrive then
    Exit;

  const Group = SelectedGroup;
  const Index = SelectedDrive;
  if ComboLetter.ItemIndex >= 0 then
    FGroups[Group].Drives[Index].Letter := Chr(Ord('A') + ComboLetter.ItemIndex);

  FGroups[Group].Drives[Index].RemotePath       := Trim(EditPath.Text);
  FGroups[Group].Drives[Index].UserName         := Trim(EditUser.Text);
  FGroups[Group].Drives[Index].Caption          := Trim(EditCaption.Text);
  FGroups[Group].Drives[Index].ConnectWithGroup := CheckConnectWithGroup.Checked;
  ListDrives.Invalidate;
end;

procedure TFormDriveEditor.ComboGroupChange(Sender: TObject);
begin
  if FUpdating or not HasSelectedDrive then
    Exit;

  MoveDriveToGroup(SelectedGroup, SelectedDrive, ComboGroup.ItemIndex);
end;

procedure TFormDriveEditor.ButtonOpenIniClick(Sender: TObject);
begin
  ShellExecute(Handle, 'open', PChar(FFileName), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormDriveEditor.ButtonSaveClick(Sender: TObject);
begin
  if not IsValid or not ConfirmEmptyGroups then
    Exit;

  try
    TNetDriveConfig.Save(FFileName, TDriveGroup.Flatten(FGroups));
  except
    on E: EInOutError do
    begin
      ShowSaveError(E.Message);
      Exit;
    end;
    on E: EStreamError do
    begin
      ShowSaveError(E.Message);
      Exit;
    end;
  end;

  ModalResult := mrOk;
end;

procedure TFormDriveEditor.ShowSaveError(const Reason: string);
begin
  const Message = Format('Die Konfiguration konnte nicht gespeichert werden:%s%s%s%s', [sLineBreak + sLineBreak, FFileName, sLineBreak + sLineBreak, Reason]);
  MessageDlg(Message, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
end;

function TFormDriveEditor.IsValid: Boolean;
begin
  for var GroupIndex := 0 to High(FGroups) do
  begin
    for var DriveIndex := 0 to High(FGroups[GroupIndex].Drives) do
    begin
      const Drive = FGroups[GroupIndex].Drives[DriveIndex];
      if not TNetDriveConfig.IsValidRemotePath(Drive.RemotePath) then
      begin
        SelectInvalidDrive(GroupIndex, DriveIndex, Format('%s: Der Pfad muss ein UNC-Pfad sein, z.B. \\server\freigabe', [Drive.LocalName]), EditPath);
        Exit(False);
      end;
    end;
  end;

  Result := True;
end;

procedure TFormDriveEditor.SelectInvalidDrive(const GroupIndex, DriveIndex: Integer; const Message: string; const Control: TWinControl);
begin
  ListGroups.ItemIndex := GroupIndex;
  FillDriveList(DriveIndex);
  MessageDlg(Message, TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
  Control.SetFocus;
end;

function TFormDriveEditor.ConfirmEmptyGroups: Boolean;
begin
  var Empty: TArray<string> := [];
  for var Group in FGroups do
  begin
    if Length(Group.Drives) = 0 then
      Empty := Empty + [Group.Name];
  end;

  if Length(Empty) = 0 then
    Exit(True);

  const Question = Format('Gruppen ohne Laufwerke werden nicht gespeichert:%s%s%sTrotzdem speichern?', [sLineBreak, string.Join(', ', Empty), sLineBreak + sLineBreak]);
  Result := (MessageDlg(Question, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) = mrYes);
end;

procedure TFormDriveEditor.ListGroupsDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  const ListBox = Control as TListBox;
  DrawListItemBackground(ListBox, Rect, State);

  const Left  = Rect.Left + ListBox.ScaleValue(ItemTextLeft);
  const Right = Rect.Right - ListBox.ScaleValue(ItemTextRight);
  TFluentTheme.SetFont(ListBox.Canvas, ListBox.CurrentPPI, TFluentTheme.FontText, ItemSmallSize, [], TFluentTheme.ColorTextSecondary);
  TFluentTheme.DrawTextIn(ListBox.Canvas, IntToStr(Length(FGroups[Index].Drives)), System.Types.Rect(Left, Rect.Top, Right, Rect.Bottom), DT_RIGHT or DT_VCENTER or DT_SINGLELINE);

  TFluentTheme.SetFont(ListBox.Canvas, ListBox.CurrentPPI, TFluentTheme.FontText, ItemFontSize, [], TFluentTheme.ColorTextPrimary);
  TFluentTheme.DrawTextIn(ListBox.Canvas, FGroups[Index].Name, System.Types.Rect(Left, Rect.Top, Right - ListBox.ScaleValue(24), Rect.Bottom), DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  FinishListItem(ListBox, Rect, State);
end;

procedure TFormDriveEditor.ListDrivesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  const ListBox = Control as TListBox;
  DrawListItemBackground(ListBox, Rect, State);
  if (SelectedGroup < 0) or (Index > High(FGroups[SelectedGroup].Drives)) then
  begin
    FinishListItem(ListBox, Rect, State);
    Exit;
  end;

  const Drive  = FGroups[SelectedGroup].Drives[Index];
  const Left   = Rect.Left + ListBox.ScaleValue(ItemTextLeft);
  const Right  = Rect.Right - ListBox.ScaleValue(ItemTextRight);
  const Middle = Rect.Top + Rect.Height div 2;

  TFluentTheme.SetFont(ListBox.Canvas, ListBox.CurrentPPI, TFluentTheme.FontText, ItemFontSize, [TFontStyle.fsBold], TFluentTheme.ColorTextPrimary);
  TFluentTheme.DrawTextIn(ListBox.Canvas, Format('%s  %s', [Drive.LocalName, Drive.Caption]), System.Types.Rect(Left, Rect.Top, Right, Middle), DT_LEFT or DT_BOTTOM or DT_SINGLELINE or DT_END_ELLIPSIS);

  TFluentTheme.SetFont(ListBox.Canvas, ListBox.CurrentPPI, TFluentTheme.FontText, ItemSmallSize, [], TFluentTheme.ColorTextSecondary);
  TFluentTheme.DrawTextIn(ListBox.Canvas, Drive.RemotePath, System.Types.Rect(Left, Middle + ListBox.ScaleValue(2), Right, Rect.Bottom), DT_LEFT or DT_TOP or DT_SINGLELINE or DT_PATH_ELLIPSIS);

  FinishListItem(ListBox, Rect, State);
end;

procedure TFormDriveEditor.DrawListItemBackground(const ListBox: TListBox; const Bounds: TRect; const State: TOwnerDrawState);
begin
  ListBox.Canvas.Brush.Style := bsSolid;
  ListBox.Canvas.Brush.Color := TFluentTheme.ColorCard;
  ListBox.Canvas.FillRect(Bounds);
  if not (odSelected in State) then
    Exit;

  var Item := Bounds;
  Item.Inflate(-ListBox.ScaleValue(ItemInset), -ListBox.ScaleValue(ItemInset) div 2);
  TFluentTheme.FillRoundRect(ListBox.Canvas, Item, ListBox.ScaleValue(ItemRadius), TFluentTheme.ColorControlPressed, TFluentTheme.ColorControlPressed);

  const PillTop = Item.Top + (Item.Height - ListBox.ScaleValue(PillHeight)) div 2;
  const Pill    = System.Types.Rect(Item.Left + ListBox.ScaleValue(2), PillTop, Item.Left + ListBox.ScaleValue(2 + PillWidth), PillTop + ListBox.ScaleValue(PillHeight));
  TFluentTheme.FillRoundRect(ListBox.Canvas, Pill, 1, TFluentTheme.ColorAccent, TFluentTheme.ColorAccent);
end;

procedure TFormDriveEditor.FinishListItem(const ListBox: TListBox; const Bounds: TRect; const State: TOwnerDrawState);
begin
  if odFocused in State then
    ListBox.Canvas.DrawFocusRect(Bounds);
end;

end.
