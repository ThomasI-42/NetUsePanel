unit NetUsePanel.Ui.DriveTile;

interface

uses
  Winapi.Messages,
  System.Types,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  NetUse.Drive;

type
  TDriveTile = class(TCustomControl)
  private
    FLetter: string;
    FDriveCaption: string;
    FState: TDriveState;
    FHot: Boolean;
    FPressed: Boolean;

    procedure SetLetter(const Value: string);
    procedure SetDriveCaption(const Value: string);
    procedure SetState(const Value: TDriveState);
    procedure SetHot(const Value: Boolean);
    procedure SetPressed(const Value: Boolean);
    function FillColor: TColor;
    function BorderColor: TColor;
    function TextColor: TColor;
    function StateGlyph: string;
    function StateGlyphColor: TColor;
    procedure PaintLetter;
    procedure PaintDriveCaption;
    procedure PaintStateGlyph;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;

  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;

  public
    constructor Create(Owner: TComponent); override;

    property Letter: string read FLetter write SetLetter;
    property DriveCaption: string read FDriveCaption write SetDriveCaption;
    property State: TDriveState read FState write SetState;
    property OnClick;
  end;

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  NetUsePanel.Ui.Theme;

const
  TileRadius      = 6;
  TilePadding     = 8;
  GlyphSize       = 18;
  LetterFontSize  = 20;
  CaptionFontSize = 9;
  GlyphFontSize   = 10;
  GlyphConnected  = #$E73E;
  GlyphOccupied   = #$E7BA;
  GlyphBusy       = #$E895;

constructor TDriveTile.Create(Owner: TComponent);
begin
  inherited Create(Owner);
  ControlStyle   := ControlStyle + [csOpaque] - [csSetCaption, csDoubleClicks];
  DoubleBuffered := True;
  ShowHint       := True;
end;

procedure TDriveTile.SetLetter(const Value: string);
begin
  FLetter := Value;
  Invalidate;
end;

procedure TDriveTile.SetDriveCaption(const Value: string);
begin
  FDriveCaption := Value;
  Invalidate;
end;

procedure TDriveTile.SetState(const Value: TDriveState);
begin
  if FState = Value then
    Exit;

  FState := Value;
  Invalidate;
end;

procedure TDriveTile.SetHot(const Value: Boolean);
begin
  if FHot = Value then
    Exit;

  FHot := Value;
  Invalidate;
end;

procedure TDriveTile.SetPressed(const Value: Boolean);
begin
  if FPressed = Value then
    Exit;

  FPressed := Value;
  Invalidate;
end;

procedure TDriveTile.Paint;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Parent.Brush.Color;
  Canvas.FillRect(ClientRect);
  TFluentTheme.FillRoundRect(Canvas, ClientRect, ScaleValue(TileRadius), FillColor, BorderColor);
  PaintLetter;
  PaintDriveCaption;
  PaintStateGlyph;
end;

procedure TDriveTile.PaintLetter;
begin
  TFluentTheme.SetFont(Canvas, CurrentPPI, TFluentTheme.FontDisplay, LetterFontSize, [TFontStyle.fsBold], TextColor);
  const Bounds = Rect(0, ScaleValue(TilePadding), Width, Height * 11 div 20);
  TFluentTheme.DrawTextIn(Canvas, Format('%s:', [FLetter]), Bounds, DT_CENTER or DT_BOTTOM or DT_SINGLELINE);
end;

procedure TDriveTile.PaintDriveCaption;
begin
  TFluentTheme.SetFont(Canvas, CurrentPPI, TFluentTheme.FontText, CaptionFontSize, [], TextColor);
  const Padding = ScaleValue(TilePadding);
  const Bounds  = Rect(Padding, Height * 11 div 20 + ScaleValue(2), Width - Padding, Height - Padding);
  TFluentTheme.DrawTextIn(Canvas, FDriveCaption, Bounds, DT_CENTER or DT_TOP or DT_WORDBREAK or DT_END_ELLIPSIS or DT_EDITCONTROL);
end;

procedure TDriveTile.PaintStateGlyph;
begin
  const Glyph = StateGlyph;
  if Glyph.IsEmpty then
    Exit;

  TFluentTheme.SetFont(Canvas, CurrentPPI, TFluentTheme.FontIcons, GlyphFontSize, [], StateGlyphColor);
  const Padding = ScaleValue(TilePadding) div 2;
  const Size    = ScaleValue(GlyphSize);
  const Bounds  = Rect(Width - Padding - Size, Padding, Width - Padding, Padding + Size);
  TFluentTheme.DrawTextIn(Canvas, Glyph, Bounds, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

function TDriveTile.FillColor: TColor;
begin
  case FState of
    TDriveState.Connected:
      begin
        if FPressed then
          Result := TFluentTheme.ColorAccentPressed
        else if FHot then
          Result := TFluentTheme.ColorAccentHover
        else
          Result := TFluentTheme.ColorAccent;
      end;
    TDriveState.Disconnected,
    TDriveState.Occupied:
      begin
        if FPressed then
          Result := TFluentTheme.ColorControlPressed
        else if FHot then
          Result := TFluentTheme.ColorControlHover
        else
          Result := TFluentTheme.ColorControl;
      end;
    TDriveState.Busy:
      Result := TFluentTheme.ColorControlPressed;
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(FState)]);
  end;
end;

function TDriveTile.BorderColor: TColor;
begin
  case FState of
    TDriveState.Connected:
      Result := TFluentTheme.ColorAccent;
    TDriveState.Occupied:
      Result := TFluentTheme.ColorWarning;
    TDriveState.Disconnected,
    TDriveState.Busy:
      Result := TFluentTheme.ColorControlBorder;
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(FState)]);
  end;
end;

function TDriveTile.TextColor: TColor;
begin
  case FState of
    TDriveState.Connected:
      Result := TFluentTheme.ColorTextOnAccent;
    TDriveState.Disconnected,
    TDriveState.Occupied:
      Result := TFluentTheme.ColorTextPrimary;
    TDriveState.Busy:
      Result := TFluentTheme.ColorTextDisabled;
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(FState)]);
  end;
end;

function TDriveTile.StateGlyph: string;
begin
  case FState of
    TDriveState.Connected:
      Result := GlyphConnected;
    TDriveState.Occupied:
      Result := GlyphOccupied;
    TDriveState.Busy:
      Result := GlyphBusy;
    TDriveState.Disconnected:
      Result := '';
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(FState)]);
  end;
end;

function TDriveTile.StateGlyphColor: TColor;
begin
  case FState of
    TDriveState.Connected:
      Result := TFluentTheme.ColorTextOnAccent;
    TDriveState.Occupied:
      Result := TFluentTheme.ColorWarning;
    TDriveState.Disconnected,
    TDriveState.Busy:
      Result := TFluentTheme.ColorTextSecondary;
  else
    raise EInvalidOpException.CreateFmt('Unhandled drive state %d', [Ord(FState)]);
  end;
end;

procedure TDriveTile.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if Button = TMouseButton.mbLeft then
    SetPressed(True);
end;

procedure TDriveTile.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  SetPressed(False);
  inherited;
end;

procedure TDriveTile.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  SetHot(True);
end;

procedure TDriveTile.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  SetHot(False);
  SetPressed(False);
end;

procedure TDriveTile.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

end.
