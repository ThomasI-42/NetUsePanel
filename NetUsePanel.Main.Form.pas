unit NetUsePanel.Main.Form;

{$SCOPEDENUMS ON}

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  NetUse.Drive,
  NetUsePanel.Ui.Card,
  NetUsePanel.Ui.DriveTile;

type
  TFormNetUsePanel = class(TForm)
    PanelHeader: TPanel;
    LabelTitle: TLabel;
    ScrollBoxDrives: TScrollBox;
    SplitterLog: TSplitter;
    MemoLog: TMemo;
    TimerRefresh: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure TimerRefreshTimer(Sender: TObject);
  private
    FConfigFileName: string;
    FDrives: TArray<TNetDrive>;
    FDriveTiles: TArray<TDriveTile>;
    FBusy: TArray<Boolean>;
    FGroups: TArray<string>;
    FPromptLock: TCriticalSection;
    FRunningJobs: Integer;
    FCloseRequested: Boolean;
    FHeaderButtons: TArray<TControl>;

    procedure BuildHeaderButtons;
    procedure CreateHeaderButton(const Caption: string; const Width: Integer; const OnClick: TNotifyEvent);
    procedure LayoutHeader;
    function HeaderButtonsWidth: Integer;
    function LayoutHeaderButtonsInline(const RowHeight: Integer): Integer;
    function LayoutHeaderButtonsWrapped(const RowHeight: Integer): Integer;
    procedure BuildLogCard;
    procedure RefreshClick(Sender: TObject);
    procedure EditDrivesClick(Sender: TObject);
    procedure ReloadConfigClick(Sender: TObject);
    procedure DisconnectAllClick(Sender: TObject);
    procedure LoadConfig;
    procedure ClearDriveControls;
    procedure CollectGroups;
    procedure BuildDriveControls;
    procedure CreateEmptyStateCard;
    function CreateGroupCard(const GroupIndex: Integer): TFlowPanel;
    procedure CreateGroupButton(const Card: TCardPanel; const GroupIndex: Integer; const Caption: string; const OnClick: TNotifyEvent);
    procedure GroupCardResize(Sender: TObject);
    procedure LayoutGroupButtons(const Card: TCardPanel);
    procedure CreateDriveTile(const Parent: TWinControl; const Index: Integer);
    procedure FlowPanelResize(Sender: TObject);
    procedure DriveTileClick(Sender: TObject);
    procedure GroupConnectClick(Sender: TObject);
    procedure GroupDisconnectClick(Sender: TObject);
    procedure StartConnectJob(const Indices: TArray<Integer>);
    function ConnectInWorker(const Index: Integer; const Owner: HWND): string;
    procedure FinishConnect(const Index: Integer; const Failure: string);
    procedure FinishJob(const Failures: TArray<string>);
    function DisconnectLocalName(const LocalName: string): string;
    function ConfirmForcedDisconnect(const LocalName: string): Boolean;
    procedure ShowFailures(const Failures: TArray<string>);
    procedure RefreshStates;
    function StateOf(const Index: Integer): TDriveState;
    procedure ApplyState(const Index: Integer; const State: TDriveState);
    procedure Log(const Text: string);

  protected
    procedure CreateWnd; override;
    procedure Resize; override;
  end;

var
  FormNetUsePanel: TFormNetUsePanel;

implementation

{$R *.dfm}

uses
  Winapi.Dwmapi,
  System.UITypes,
  System.IOUtils,
  Vcl.Graphics,
  Vcl.Dialogs,
  NetUse.Drive.Config,
  NetUse.Connection,
  NetUsePanel.Ui.Theme,
  NetUsePanel.Ui.FluentButton,
  NetUsePanel.Ui.WindowPlacement,
  NetUsePanel.Config.Editor.Form;

const
  PageMargin         = 24;
  CardGap            = 12;
  CardPadding        = 12;
  CardHeaderHeight   = 48;
  TileWidth          = 128;
  TileHeight         = 104;
  TileGap            = 4;
  GroupButtonWidth   = 112;
  GroupButtonGap     = 8;
  GroupButtonHeight  = 30;
  GroupButtonTop     = 10;
  HeaderHeight       = 64;
  HeaderRightMargin  = 20;
  HeaderButtonHeight = 32;
  HeaderButtonGap    = 4;
  HeaderWrapBottom   = 12;
  LogCardHeight      = 150;
  LogCardHeader      = 44;
  EmptyCardHeight    = 160;
  EmptyButtonWidth   = 170;
  ConfigExtension    = '.ini';
  ParagraphSeparator = sLineBreak + sLineBreak;

procedure TFormNetUsePanel.FormCreate(Sender: TObject);
begin
  TWindowPlacementStore.Restore(Self);
  FPromptLock := TCriticalSection.Create;
  if ParamCount >= 1 then
    FConfigFileName := ParamStr(1)
  else
    FConfigFileName := TPath.ChangeExtension(Application.ExeName, ConfigExtension);

  BuildHeaderButtons;
  LayoutHeader;
  BuildLogCard;
  LoadConfig;
end;

procedure TFormNetUsePanel.FormDestroy(Sender: TObject);
begin
  FPromptLock.Free;
end;

procedure TFormNetUsePanel.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  TWindowPlacementStore.Save(Self);
  CanClose := (FRunningJobs = 0);
  if CanClose then
    Exit;

  FCloseRequested := True;
  TimerRefresh.Enabled := False;
  Hide;
end;

procedure TFormNetUsePanel.TimerRefreshTimer(Sender: TObject);
begin
  RefreshStates;
end;

procedure TFormNetUsePanel.CreateWnd;
begin
  inherited;
  var CaptionColor: COLORREF := ColorToRGB(TFluentTheme.ColorWindow);
  DwmSetWindowAttribute(Handle, DWMWA_CAPTION_COLOR, @CaptionColor, SizeOf(CaptionColor));
end;

procedure TFormNetUsePanel.Resize;
begin
  inherited;
  if Length(FHeaderButtons) > 0 then
    LayoutHeader;
end;

procedure TFormNetUsePanel.BuildHeaderButtons;
begin
  CreateHeaderButton('Aktualisieren', 112, RefreshClick);
  CreateHeaderButton('Bearbeiten …', 112, EditDrivesClick);
  CreateHeaderButton('INI neu laden', 112, ReloadConfigClick);
  CreateHeaderButton('Alle Netzlaufwerke trennen', 196, DisconnectAllClick);
end;

procedure TFormNetUsePanel.CreateHeaderButton(const Caption: string; const Width: Integer; const OnClick: TNotifyEvent);
begin
  const Button = TFluentButton.Create(PanelHeader);
  Button.Parent  := PanelHeader;
  Button.Width   := ScaleValue(Width);
  Button.Height  := ScaleValue(HeaderButtonHeight);
  Button.Caption := Caption;
  Button.OnClick := OnClick;
  FHeaderButtons := FHeaderButtons + [Button];
end;

procedure TFormNetUsePanel.LayoutHeader;
begin
  const RowHeight = ScaleValue(HeaderHeight);
  const TitleLeft = ScaleValue(PageMargin);
  LabelTitle.SetBounds(TitleLeft, (RowHeight - LabelTitle.Height) div 2, LabelTitle.Width, LabelTitle.Height);

  const InlineWidth = (TitleLeft + LabelTitle.Width + ScaleValue(PageMargin) + HeaderButtonsWidth + ScaleValue(HeaderRightMargin));
  if InlineWidth <= PanelHeader.ClientWidth then
    PanelHeader.Height := LayoutHeaderButtonsInline(RowHeight)
  else
    PanelHeader.Height := LayoutHeaderButtonsWrapped(RowHeight);
end;

function TFormNetUsePanel.HeaderButtonsWidth: Integer;
begin
  Result := 0;
  for var Button in FHeaderButtons do
  begin
    Inc(Result, Button.Width + ScaleValue(HeaderButtonGap));
  end;
  Dec(Result, ScaleValue(HeaderButtonGap));
end;

function TFormNetUsePanel.LayoutHeaderButtonsInline(const RowHeight: Integer): Integer;
begin
  const ButtonHeight = ScaleValue(HeaderButtonHeight);
  const Top          = (RowHeight - ButtonHeight) div 2;
  var Left           := PanelHeader.ClientWidth - ScaleValue(HeaderRightMargin) - HeaderButtonsWidth;
  for var Button in FHeaderButtons do
  begin
    Button.SetBounds(Left, Top, Button.Width, ButtonHeight);
    Inc(Left, Button.Width + ScaleValue(HeaderButtonGap));
  end;
  Result := RowHeight;
end;

function TFormNetUsePanel.LayoutHeaderButtonsWrapped(const RowHeight: Integer): Integer;
begin
  const ButtonHeight = ScaleValue(HeaderButtonHeight);
  const Gap          = ScaleValue(HeaderButtonGap);
  const RowStart     = ScaleValue(PageMargin);
  const RowEnd       = PanelHeader.ClientWidth - ScaleValue(HeaderRightMargin);
  var Left           := RowStart;
  var Top            := RowHeight - ScaleValue(HeaderWrapBottom);
  for var Button in FHeaderButtons do
  begin
    if (Left > RowStart) and (Left + Button.Width > RowEnd) then
    begin
      Left := RowStart;
      Inc(Top, ButtonHeight + Gap);
    end;
    Button.SetBounds(Left, Top, Button.Width, ButtonHeight);
    Inc(Left, Button.Width + Gap);
  end;
  Result := Top + ButtonHeight + ScaleValue(HeaderWrapBottom);
end;

procedure TFormNetUsePanel.BuildLogCard;
begin
  const Card = TCardPanel.Create(Self);
  Card.Parent           := Self;
  Card.Top              := ClientHeight;
  Card.Align            := alBottom;
  Card.AlignWithMargins := True;
  Card.Margins.SetBounds(ScaleValue(PageMargin), 0, ScaleValue(PageMargin), ScaleValue(PageMargin));
  Card.Padding.SetBounds(ScaleValue(16), ScaleValue(LogCardHeader), ScaleValue(16), ScaleValue(CardPadding));
  Card.Height           := ScaleValue(LogCardHeight);
  Card.Caption          := 'Protokoll';

  MemoLog.Parent := Card;
  MemoLog.Align  := alClient;
  SplitterLog.Top := Card.Top - SplitterLog.Height;
end;

procedure TFormNetUsePanel.RefreshClick(Sender: TObject);
begin
  RefreshStates;
end;

procedure TFormNetUsePanel.EditDrivesClick(Sender: TObject);
begin
  if FRunningJobs > 0 then
  begin
    MessageDlg('Es laufen noch Verbindungsversuche. Bitte warten, bis sie abgeschlossen sind.', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
    Exit;
  end;

  try
    if TFormDriveEditor.Execute(Self, FConfigFileName) then
    begin
      Log('Konfiguration gespeichert');
      TThread.ForceQueue(nil,
        procedure
        begin
          LoadConfig;
        end);
    end;
  except
    on E: ENetDriveConfigError do
      MessageDlg(Format('Konfiguration konnte nicht geladen werden:%s%s', [ParagraphSeparator, E.Message]), TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
  end;
end;

procedure TFormNetUsePanel.ReloadConfigClick(Sender: TObject);
begin
  if FRunningJobs > 0 then
  begin
    MessageDlg('Es laufen noch Verbindungsversuche. Bitte warten, bis sie abgeschlossen sind.', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
    Exit;
  end;

  LoadConfig;
end;

procedure TFormNetUsePanel.DisconnectAllClick(Sender: TObject);
begin
  const Letters = TNetConnection.RemoteDriveLetters;
  if Length(Letters) = 0 then
  begin
    Log('Keine Netzlaufwerke verbunden');
    Exit;
  end;

  const Question = Format('Alle %d Netzlaufwerke trennen (auch die nicht konfigurierten)?', [Length(Letters)]);
  if MessageDlg(Question, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) <> mrYes then
    Exit;

  var Failures: TArray<string> := [];
  for var Letter in Letters do
  begin
    const Failure = DisconnectLocalName(Format('%s:', [Letter]));
    if not Failure.IsEmpty then
      Failures := Failures + [Failure];
  end;

  ShowFailures(Failures);
  RefreshStates;
end;

procedure TFormNetUsePanel.LoadConfig;
begin
  ClearDriveControls;
  try
    FDrives := TNetDriveConfig.Load(FConfigFileName);
    if TFile.Exists(FConfigFileName) then
      Log(Format('%d Laufwerke aus %s geladen', [Length(FDrives), FConfigFileName]))
    else
      Log(Format('Keine Konfiguration gefunden – sie wird beim Speichern angelegt: %s', [FConfigFileName]));
  except
    on E: ENetDriveConfigError do
    begin
      FDrives := [];
      Log(E.Message);
      MessageDlg(Format('Konfiguration konnte nicht geladen werden:%s%s', [ParagraphSeparator, E.Message]), TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
    end;
  end;

  SetLength(FBusy, Length(FDrives));
  SetLength(FDriveTiles, Length(FDrives));
  CollectGroups;
  BuildDriveControls;
  RefreshStates;
end;

procedure TFormNetUsePanel.ClearDriveControls;
begin
  while ScrollBoxDrives.ControlCount > 0 do
  begin
    ScrollBoxDrives.Controls[0].Free;
  end;

  FDriveTiles := [];
end;

procedure TFormNetUsePanel.CollectGroups;
begin
  FGroups := [];
  for var Drive in FDrives do
  begin
    var Known := False;
    for var Group in FGroups do
    begin
      Known := Known or SameText(Group, Drive.Group);
    end;

    if not Known then
      FGroups := FGroups + [Drive.Group];
  end;
end;

procedure TFormNetUsePanel.BuildDriveControls;
begin
  if Length(FGroups) = 0 then
  begin
    CreateEmptyStateCard;
    Exit;
  end;

  for var GroupIndex := 0 to High(FGroups) do
  begin
    const FlowPanel = CreateGroupCard(GroupIndex);
    for var Index := 0 to High(FDrives) do
    begin
      if SameText(FDrives[Index].Group, FGroups[GroupIndex]) then
        CreateDriveTile(FlowPanel, Index);
    end;
  end;
end;

procedure TFormNetUsePanel.CreateEmptyStateCard;
begin
  const Card = TCardPanel.Create(ScrollBoxDrives);
  Card.Parent           := ScrollBoxDrives;
  Card.Align            := alTop;
  Card.AlignWithMargins := True;
  Card.Margins.SetBounds(ScaleValue(PageMargin), 0, ScaleValue(PageMargin), ScaleValue(CardGap));
  Card.Height           := ScaleValue(EmptyCardHeight);
  Card.Caption          := 'Noch keine Laufwerke erfasst';

  const Info = TLabel.Create(Card);
  Info.Parent     := Card;
  Info.AutoSize   := False;
  Info.WordWrap   := True;
  Info.SetBounds(ScaleValue(16), ScaleValue(CardHeaderHeight), Card.ClientWidth - ScaleValue(32), ScaleValue(40));
  Info.Anchors    := [akLeft, akTop, akRight];
  Info.Font.Color := TFluentTheme.ColorTextSecondary;
  Info.Caption    := 'Lege eine Gruppe an und erfasse darin deine Netzlaufwerke. Die Konfiguration wird beim Speichern als INI-Datei neben dem Programm abgelegt.';

  const Button = TFluentButton.Create(Card);
  Button.Parent  := Card;
  Button.SetBounds(ScaleValue(16), ScaleValue(CardHeaderHeight + 48), ScaleValue(EmptyButtonWidth), ScaleValue(GroupButtonHeight + 2));
  Button.Accent  := True;
  Button.Caption := 'Laufwerke erfassen';
  Button.OnClick := EditDrivesClick;
end;

function TFormNetUsePanel.CreateGroupCard(const GroupIndex: Integer): TFlowPanel;
begin
  const Card = TCardPanel.Create(ScrollBoxDrives);
  Card.Parent           := ScrollBoxDrives;
  Card.Top              := MaxInt div 2;
  Card.Align            := alTop;
  Card.AlignWithMargins := True;
  Card.Margins.SetBounds(ScaleValue(PageMargin), 0, ScaleValue(PageMargin), ScaleValue(CardGap));
  Card.Padding.SetBounds(ScaleValue(CardPadding), ScaleValue(CardHeaderHeight), ScaleValue(CardPadding), ScaleValue(CardPadding));
  Card.Caption          := FGroups[GroupIndex];

  CreateGroupButton(Card, GroupIndex, 'Alle verbinden', GroupConnectClick);
  CreateGroupButton(Card, GroupIndex, 'Alle trennen', GroupDisconnectClick);
  Card.OnResize := GroupCardResize;
  LayoutGroupButtons(Card);

  Result := TFlowPanel.Create(Card);
  Result.Parent           := Card;
  Result.Align            := alTop;
  Result.BevelOuter       := bvNone;
  Result.ParentBackground := False;
  Result.Color            := TFluentTheme.ColorCard;
  Result.AutoWrap         := True;
  Result.AutoSize         := True;
  Result.OnResize         := FlowPanelResize;
end;

procedure TFormNetUsePanel.CreateGroupButton(const Card: TCardPanel; const GroupIndex: Integer; const Caption: string; const OnClick: TNotifyEvent);
begin
  const Button = TFluentButton.Create(Card);
  Button.Parent  := Card;
  Button.SetBounds(0, ScaleValue(GroupButtonTop), ScaleValue(GroupButtonWidth), ScaleValue(GroupButtonHeight));
  Button.Caption := Caption;
  Button.Tag     := GroupIndex;
  Button.OnClick := OnClick;
end;

procedure TFormNetUsePanel.GroupCardResize(Sender: TObject);
begin
  LayoutGroupButtons(Sender as TCardPanel);
end;

procedure TFormNetUsePanel.LayoutGroupButtons(const Card: TCardPanel);
begin
  var Right := Card.ClientWidth - ScaleValue(CardPadding);
  for var Index := Card.ControlCount - 1 downto 0 do
  begin
    const Control = Card.Controls[Index];
    if Control is TFluentButton then
    begin
      Control.Left := Right - Control.Width;
      Dec(Right, Control.Width + ScaleValue(GroupButtonGap));
    end;
  end;
end;

procedure TFormNetUsePanel.CreateDriveTile(const Parent: TWinControl; const Index: Integer);
begin
  const Tile = TDriveTile.Create(Parent);
  Tile.Parent           := Parent;
  Tile.AlignWithMargins := True;
  Tile.Margins.SetBounds(ScaleValue(TileGap), ScaleValue(TileGap), ScaleValue(TileGap), ScaleValue(TileGap));
  Tile.Width            := ScaleValue(TileWidth);
  Tile.Height           := ScaleValue(TileHeight);
  Tile.Letter           := FDrives[Index].Letter;
  Tile.DriveCaption     := FDrives[Index].Caption;
  Tile.Tag              := Index;
  Tile.OnClick          := DriveTileClick;
  FDriveTiles[Index]    := Tile;
end;

procedure TFormNetUsePanel.FlowPanelResize(Sender: TObject);
begin
  const FlowPanel = Sender as TFlowPanel;
  FlowPanel.Parent.Height := FlowPanel.BoundsRect.Bottom + FlowPanel.Parent.Padding.Bottom;
end;

procedure TFormNetUsePanel.DriveTileClick(Sender: TObject);
begin
  const Index = (Sender as TDriveTile).Tag;
  if FBusy[Index] then
    Exit;

  if StateOf(Index) = TDriveState.Connected then
  begin
    const Failure = DisconnectLocalName(FDrives[Index].LocalName);
    if not Failure.IsEmpty then
      ShowFailures([Failure]);
  end
  else
  begin
    StartConnectJob([Index]);
  end;

  RefreshStates;
end;

procedure TFormNetUsePanel.GroupConnectClick(Sender: TObject);
begin
  const Group = FGroups[(Sender as TFluentButton).Tag];
  var Indices: TArray<Integer> := [];
  for var Index := 0 to High(FDrives) do
  begin
    const Wanted = (SameText(FDrives[Index].Group, Group) and FDrives[Index].ConnectWithGroup);
    if Wanted and (StateOf(Index) in [TDriveState.Disconnected, TDriveState.Occupied]) then
      Indices := Indices + [Index];
  end;

  if Length(Indices) = 0 then
  begin
    Log(Format('Gruppe %s: alle Laufwerke sind bereits verbunden', [Group]));
    Exit;
  end;

  StartConnectJob(Indices);
end;

procedure TFormNetUsePanel.GroupDisconnectClick(Sender: TObject);
begin
  const Group = FGroups[(Sender as TFluentButton).Tag];
  var Failures: TArray<string> := [];
  for var Index := 0 to High(FDrives) do
  begin
    if SameText(FDrives[Index].Group, Group) and (StateOf(Index) = TDriveState.Connected) then
    begin
      const Failure = DisconnectLocalName(FDrives[Index].LocalName);
      if not Failure.IsEmpty then
        Failures := Failures + [Failure];
    end;
  end;

  ShowFailures(Failures);
  RefreshStates;
end;

procedure TFormNetUsePanel.StartConnectJob(const Indices: TArray<Integer>);
begin
  for var Index in Indices do
  begin
    FBusy[Index] := True;
    Log(Format('Verbinde %s mit %s ...', [FDrives[Index].LocalName, FDrives[Index].RemotePath]));
  end;

  Inc(FRunningJobs);
  RefreshStates;

  var Owner := Handle;
  TThread.CreateAnonymousThread(
    procedure
    begin
      var Failures: TArray<string> := [];
      try
        for var Index in Indices do
        begin
          const Failure = ConnectInWorker(Index, Owner);
          if not Failure.IsEmpty then
            Failures := Failures + [Failure];
        end;
      finally
        var AllFailures := Failures;
        TThread.Queue(nil,
          procedure
          begin
            FinishJob(AllFailures);
          end);
      end;
    end).Start;
end;

function TFormNetUsePanel.ConnectInWorker(const Index: Integer; const Owner: HWND): string;
begin
  var Drive   := FDrives[Index];
  var Code    := TNetConnection.Connect(Drive.LocalName, Drive.RemotePath);
  var Message := TNetConnection.ErrorText(Code);

  if TNetConnection.IsCredentialError(Code) then
  begin
    FPromptLock.Enter;
    try
      TThread.Synchronize(nil,
        procedure
        begin
          Code    := TNetConnection.ConnectInteractive(Owner, Drive.LocalName, Drive.RemotePath, Drive.UserName);
          Message := TNetConnection.ErrorText(Code);
        end);
    finally
      FPromptLock.Leave;
    end;
  end;

  Result := '';
  if Code <> NO_ERROR then
    Result := Format('%s (%s) konnte nicht verbunden werden:%s%s', [Drive.LocalName, Drive.RemotePath, sLineBreak, Message]);

  var Failure := Result;
  TThread.Queue(nil,
    procedure
    begin
      FinishConnect(Index, Failure);
    end);
end;

procedure TFormNetUsePanel.FinishConnect(const Index: Integer; const Failure: string);
begin
  FBusy[Index] := False;
  if Failure.IsEmpty then
    Log(Format('%s verbunden mit %s', [FDrives[Index].LocalName, FDrives[Index].RemotePath]))
  else
    Log(Failure.Replace(sLineBreak, ' '));

  RefreshStates;
end;

procedure TFormNetUsePanel.FinishJob(const Failures: TArray<string>);
begin
  Dec(FRunningJobs);
  if FCloseRequested then
  begin
    if FRunningJobs = 0 then
      Close;
    Exit;
  end;

  ShowFailures(Failures);
end;

function TFormNetUsePanel.DisconnectLocalName(const LocalName: string): string;
begin
  var Code := TNetConnection.Disconnect(LocalName, False);
  if TNetConnection.IsInUseError(Code) and ConfirmForcedDisconnect(LocalName) then
    Code := TNetConnection.Disconnect(LocalName, True);

  if Code = NO_ERROR then
  begin
    Log(Format('%s getrennt', [LocalName]));
    Exit('');
  end;

  Result := Format('%s konnte nicht getrennt werden:%s%s', [LocalName, sLineBreak, TNetConnection.ErrorText(Code)]);
  Log(Result.Replace(sLineBreak, ' '));
end;

function TFormNetUsePanel.ConfirmForcedDisconnect(const LocalName: string): Boolean;
begin
  const Question = Format('Auf %s sind noch Dateien oder Ordner geöffnet.%sTrotzdem trennen?', [LocalName, ParagraphSeparator]);
  Result := (MessageDlg(Question, TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0) = mrYes);
end;

procedure TFormNetUsePanel.ShowFailures(const Failures: TArray<string>);
begin
  if Length(Failures) = 0 then
    Exit;

  MessageDlg(string.Join(ParagraphSeparator, Failures), TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
end;

procedure TFormNetUsePanel.RefreshStates;
begin
  for var Index := 0 to High(FDriveTiles) do
  begin
    if Assigned(FDriveTiles[Index]) then
      ApplyState(Index, StateOf(Index));
  end;
end;

function TFormNetUsePanel.StateOf(const Index: Integer): TDriveState;
begin
  if FBusy[Index] then
    Exit(TDriveState.Busy);

  const CurrentPath = TNetConnection.ConnectedPath(FDrives[Index].LocalName);
  if CurrentPath.IsEmpty then
    Result := TDriveState.Disconnected
  else if SameText(CurrentPath, FDrives[Index].RemotePath) then
    Result := TDriveState.Connected
  else
    Result := TDriveState.Occupied;
end;

procedure TFormNetUsePanel.ApplyState(const Index: Integer; const State: TDriveState);
begin
  const Drive = FDrives[Index];
  const Tile  = FDriveTiles[Index];
  Tile.State   := State;
  Tile.Enabled := (State <> TDriveState.Busy);

  case State of
    TDriveState.Disconnected:
      Tile.Hint := Format('%s%sBenutzer: %s%sKlicken zum Verbinden', [Drive.RemotePath, sLineBreak, Drive.UserName, sLineBreak]);
    TDriveState.Connected:
      Tile.Hint := Format('%s%sVerbunden – klicken zum Trennen', [Drive.RemotePath, sLineBreak]);
    TDriveState.Occupied:
      Tile.Hint := Format('%s ist belegt durch %s%sKlicken, um auf %s umzuhängen', [Drive.LocalName, TNetConnection.ConnectedPath(Drive.LocalName), sLineBreak, Drive.RemotePath]);
    TDriveState.Busy:
      Tile.Hint := Format('%s wird verbunden ...', [Drive.RemotePath]);
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(State)]);
  end;
end;

procedure TFormNetUsePanel.Log(const Text: string);
begin
  MemoLog.Lines.Add(Format('%s  %s', [FormatDateTime('hh:nn:ss', Now), Text]));
end;

end.
