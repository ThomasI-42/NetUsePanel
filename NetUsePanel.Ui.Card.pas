unit NetUsePanel.Ui.Card;

interface

uses
  System.Classes,
  Vcl.ExtCtrls;

type
  TCardPanel = class(TPanel)
  private
    procedure ApplyCardStyle;

  protected
    procedure Loaded; override;
    procedure Paint; override;

  public
    constructor Create(Owner: TComponent); override;
  end;

implementation

uses
  Winapi.Windows,
  System.Types,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  NetUsePanel.Ui.Theme;

const
  CardRadius    = 8;
  TitleLeft     = 16;
  TitleTop      = 12;
  TitleHeight   = 24;
  TitleFontSize = 11;

constructor TCardPanel.Create(Owner: TComponent);
begin
  inherited Create(Owner);
  ApplyCardStyle;
end;

procedure TCardPanel.Loaded;
begin
  inherited;
  ApplyCardStyle;
end;

procedure TCardPanel.ApplyCardStyle;
begin
  BevelOuter       := bvNone;
  BevelInner       := bvNone;
  ShowCaption      := False;
  ParentBackground := False;
  ParentColor      := False;
  Color            := TFluentTheme.ColorCard;
  DoubleBuffered   := True;
end;

procedure TCardPanel.Paint;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Parent.Brush.Color;
  Canvas.FillRect(ClientRect);
  TFluentTheme.FillRoundRect(Canvas, ClientRect, ScaleValue(CardRadius), TFluentTheme.ColorCard, TFluentTheme.ColorCardBorder);
  if Caption = '' then
    Exit;

  TFluentTheme.SetFont(Canvas, CurrentPPI, TFluentTheme.FontDisplay, TitleFontSize, [TFontStyle.fsBold], TFluentTheme.ColorTextPrimary);
  const Left   = ScaleValue(TitleLeft);
  const Top    = ScaleValue(TitleTop);
  const Bounds = Rect(Left, Top, Width - Left, Top + ScaleValue(TitleHeight));
  TFluentTheme.DrawTextIn(Canvas, Caption, Bounds, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

end.
