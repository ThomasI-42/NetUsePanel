unit NetUsePanel.Ui.WindowPlacement;

interface

uses
  System.Types,
  Vcl.Forms;

type
  TWindowPlacementStore = class
  private
    class function FileName: string; static;
    class function NormalBounds(const Form: TForm): TRect; static;
    class function IsReachable(const Bounds: TRect): Boolean; static;
    class function CenterOnPrimaryMonitor(const Bounds: TRect): TRect; static;

  public
    class procedure Restore(const Form: TForm); static;
    class procedure Save(const Form: TForm); static;
  end;

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  System.IOUtils,
  System.IniFiles,
  System.Math;

const
  SectionWindow     = 'Window';
  KeyLeft           = 'Left';
  KeyTop            = 'Top';
  KeyWidth          = 'Width';
  KeyHeight         = 'Height';
  KeyMaximized      = 'Maximized';
  StoreFolder       = 'osTools\NetUsePanel';
  StoreFileName     = 'Window.ini';
  CaptionBandHeight = 32;
  MinVisibleWidth   = 120;

class procedure TWindowPlacementStore.Restore(const Form: TForm);
begin
  if not TFile.Exists(FileName) then
    Exit;

  const Ini = TMemIniFile.Create(FileName);
  try
    const Left   = Ini.ReadInteger(SectionWindow, KeyLeft, Form.Left);
    const Top    = Ini.ReadInteger(SectionWindow, KeyTop, Form.Top);
    const Width  = Max(Ini.ReadInteger(SectionWindow, KeyWidth, Form.Width), Form.Constraints.MinWidth);
    const Height = Max(Ini.ReadInteger(SectionWindow, KeyHeight, Form.Height), Form.Constraints.MinHeight);

    var Bounds := Rect(Left, Top, Left + Width, Top + Height);
    if not IsReachable(Bounds) then
      Bounds := CenterOnPrimaryMonitor(Bounds);

    Form.Position   := TPosition.poDesigned;
    Form.BoundsRect := Bounds;
    if Ini.ReadBool(SectionWindow, KeyMaximized, False) then
      Form.WindowState := TWindowState.wsMaximized;
  finally
    Ini.Free;
  end;
end;

class procedure TWindowPlacementStore.Save(const Form: TForm);
begin
  const Bounds = NormalBounds(Form);
  TDirectory.CreateDirectory(TPath.GetDirectoryName(FileName));

  const Ini = TMemIniFile.Create(FileName);
  try
    Ini.WriteInteger(SectionWindow, KeyLeft, Bounds.Left);
    Ini.WriteInteger(SectionWindow, KeyTop, Bounds.Top);
    Ini.WriteInteger(SectionWindow, KeyWidth, Bounds.Width);
    Ini.WriteInteger(SectionWindow, KeyHeight, Bounds.Height);
    Ini.WriteBool(SectionWindow, KeyMaximized, Form.WindowState = TWindowState.wsMaximized);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

class function TWindowPlacementStore.FileName: string;
begin
  Result := TPath.Combine(TPath.Combine(TPath.GetCachePath, StoreFolder), StoreFileName);
end;

class function TWindowPlacementStore.NormalBounds(const Form: TForm): TRect;
begin
  var Placement := Default(TWindowPlacement);
  Placement.length := SizeOf(Placement);
  if not GetWindowPlacement(Form.Handle, @Placement) then
    Exit(Form.BoundsRect);

  const WorkspaceOrigin = Screen.PrimaryMonitor.WorkareaRect.TopLeft;
  Result := Placement.rcNormalPosition;
  Result.Offset(WorkspaceOrigin.X, WorkspaceOrigin.Y);
end;

class function TWindowPlacementStore.IsReachable(const Bounds: TRect): Boolean;
begin
  const CaptionBand = Rect(Bounds.Left, Bounds.Top, Bounds.Right, Bounds.Top + CaptionBandHeight);
  for var Index := 0 to Screen.MonitorCount - 1 do
  begin
    const Visible = TRect.Intersect(CaptionBand, Screen.Monitors[Index].WorkareaRect);
    if (Visible.Width >= MinVisibleWidth) and (Visible.Height >= CaptionBandHeight div 2) then
      Exit(True);
  end;

  Result := False;
end;

class function TWindowPlacementStore.CenterOnPrimaryMonitor(const Bounds: TRect): TRect;
begin
  const WorkArea = Screen.PrimaryMonitor.WorkareaRect;
  const Width    = Min(Bounds.Width, WorkArea.Width);
  const Height   = Min(Bounds.Height, WorkArea.Height);
  const Left     = WorkArea.Left + (WorkArea.Width - Width) div 2;
  const Top      = WorkArea.Top + (WorkArea.Height - Height) div 2;
  Result := Rect(Left, Top, Left + Width, Top + Height);
end;

end.
