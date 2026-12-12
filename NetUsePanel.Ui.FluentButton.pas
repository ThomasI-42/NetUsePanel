unit NetUsePanel.Ui.FluentButton;

interface

uses
  Winapi.Messages,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls;

type
  TFluentButton = class(TCustomControl)
  private
    FHot: Boolean;
    FPressed: Boolean;
    FAccent: Boolean;
    FModalResult: TModalResult;

    procedure SetHot(const Value: Boolean);
    procedure SetPressed(const Value: Boolean);
    procedure SetAccent(const Value: Boolean);
    function FillColor: TColor;
    function BorderColor: TColor;
    function TextColor: TColor;
    procedure PaintFocus;
    function CaptionFontName: string;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;

  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;

  public
    constructor Create(Owner: TComponent); override;

    procedure Click; override;

  published
    property Accent: Boolean read FAccent write SetAccent default False;
    property ModalResult: TModalResult read FModalResult write FModalResult default mrNone;
    property Align;
    property AlignWithMargins;
    property Anchors;
    property Caption;
    property Enabled;
    property Hint;
    property Margins;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnClick;
  end;

implementation

uses
  Winapi.Windows,
  System.Types,
  Vcl.Forms,
  NetUsePanel.Ui.Theme;

const
  ButtonRadius    = 4;
  ButtonFontSize  = 9;
  FocusInset      = 2;
  GlyphRangeStart = $E000;

constructor TFluentButton.Create(Owner: TComponent);
begin
  inherited Create(Owner);
  ControlStyle   := ControlStyle + [csOpaque] - [csDoubleClicks];
  DoubleBuffered := True;
  TabStop        := True;
end;

procedure TFluentButton.Click;
begin
  inherited;
  if FModalResult = mrNone then
    Exit;

  const Form = GetParentForm(Self);
  if Assigned(Form) then
    Form.ModalResult := FModalResult;
end;

procedure TFluentButton.SetHot(const Value: Boolean);
begin
  if FHot = Value then
    Exit;

  FHot := Value;
  Invalidate;
end;

procedure TFluentButton.SetPressed(const Value: Boolean);
begin
  if FPressed = Value then
    Exit;

  FPressed := Value;
  Invalidate;
end;

procedure TFluentButton.SetAccent(const Value: Boolean);
begin
  FAccent := Value;
  Invalidate;
end;

procedure TFluentButton.Paint;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Parent.Brush.Color;
  Canvas.FillRect(ClientRect);
  TFluentTheme.FillRoundRect(Canvas, ClientRect, ScaleValue(ButtonRadius), FillColor, BorderColor);
  TFluentTheme.SetFont(Canvas, CurrentPPI, CaptionFontName, ButtonFontSize, [], TextColor);
  TFluentTheme.DrawTextIn(Canvas, Caption, ClientRect, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
  if Focused then
    PaintFocus;
end;

procedure TFluentButton.PaintFocus;
begin
  var Bounds := ClientRect;
  Bounds.Inflate(-ScaleValue(FocusInset), -ScaleValue(FocusInset));
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color   := TextColor;
  Canvas.Pen.Width   := 1;
  Canvas.RoundRect(Bounds, ScaleValue(ButtonRadius), ScaleValue(ButtonRadius));
end;

function TFluentButton.CaptionFontName: string;
begin
  const IsGlyph = (Length(Caption) = 1) and (Ord(Caption[1]) >= GlyphRangeStart);
  if IsGlyph then
    Exit(TFluentTheme.FontIcons);

  Result := TFluentTheme.FontText;
end;

function TFluentButton.FillColor: TColor;
begin
  if FAccent and not Enabled then
    Exit(TFluentTheme.ColorControlPressed);

  if FAccent then
  begin
    if FPressed then
      Exit(TFluentTheme.ColorAccentPressed);
    if FHot then
      Exit(TFluentTheme.ColorAccentHover);
    Exit(TFluentTheme.ColorAccent);
  end;

  if FPressed then
    Exit(TFluentTheme.ColorControlPressed);

  if FHot and Enabled then
    Exit(TFluentTheme.ColorControlHover);

  Result := TFluentTheme.ColorControl;
end;

function TFluentButton.BorderColor: TColor;
begin
  if FAccent and Enabled then
    Exit(TFluentTheme.ColorAccent);

  Result := TFluentTheme.ColorControlBorder;
end;

function TFluentButton.TextColor: TColor;
begin
  if not Enabled then
    Exit(TFluentTheme.ColorTextDisabled);

  if FAccent then
    Exit(TFluentTheme.ColorTextOnAccent);

  if FPressed then
    Exit(TFluentTheme.ColorTextSecondary);

  Result := TFluentTheme.ColorTextPrimary;
end;

procedure TFluentButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if Button = TMouseButton.mbLeft then
    SetPressed(True);
end;

procedure TFluentButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  SetPressed(False);
  inherited;
end;

procedure TFluentButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
  if (Key = VK_SPACE) or (Key = VK_RETURN) then
  begin
    Key := 0;
    Click;
  end;
end;

procedure TFluentButton.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  SetHot(True);
end;

procedure TFluentButton.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  SetHot(False);
  SetPressed(False);
end;

procedure TFluentButton.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluentButton.CMTextChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluentButton.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TFluentButton.WMKillFocus(var Message: TWMKillFocus);
begin
  inherited;
  Invalidate;
end;

end.
