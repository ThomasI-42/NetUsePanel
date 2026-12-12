unit NetUsePanel.Ui.Theme;

interface

uses
  System.Types,
  System.UITypes,
  Vcl.Graphics,
  Winapi.GDIPOBJ;

type
  TFluentTheme = class
  private
    class function CreateRoundPath(const Bounds: TRect; const Radius: Integer): TGPGraphicsPath; static;
    class function ToArgb(const Color: TColor): Cardinal; static;

  public
    const
      ColorWindow         = TColor($F3F3F3);
      ColorCard           = TColor($FFFFFF);
      ColorCardBorder     = TColor($E5E5E5);
      ColorControl        = TColor($FBFBFB);
      ColorControlHover   = TColor($F5F5F5);
      ColorControlPressed = TColor($EFEFEF);
      ColorControlBorder  = TColor($E0E0E0);
      ColorAccent         = TColor($C06700);
      ColorAccentHover    = TColor($C5751A);
      ColorAccentPressed  = TColor($CA8331);
      ColorTextPrimary    = TColor($1A1A1A);
      ColorTextSecondary  = TColor($5D5D5D);
      ColorTextDisabled   = TColor($A0A0A0);
      ColorTextOnAccent   = TColor($FFFFFF);
      ColorWarning        = TColor($0069D1);
      FontText            = 'Segoe UI Variable Text';
      FontDisplay         = 'Segoe UI Variable Display';
      FontIcons           = 'Segoe MDL2 Assets';

    class procedure FillRoundRect(const Canvas: TCanvas; const Bounds: TRect; const Radius: Integer; const Fill, Border: TColor); static;
    class procedure SetFont(const Canvas: TCanvas; const PixelsPerInch: Integer; const Name: string; const Size: Integer; const Style: TFontStyles; const Color: TColor); static;
    class procedure DrawTextIn(const Canvas: TCanvas; const Text: string; const Bounds: TRect; const Flags: Cardinal); static;
  end;

implementation

uses
  Winapi.Windows,
  Winapi.GDIPAPI;

class procedure TFluentTheme.FillRoundRect(const Canvas: TCanvas; const Bounds: TRect; const Radius: Integer; const Fill, Border: TColor);
begin
  const Graphics = TGPGraphics.Create(Canvas.Handle);
  try
    Graphics.SetSmoothingMode(SmoothingModeAntiAlias);
    const Path = CreateRoundPath(Bounds, Radius);
    try
      const Brush = TGPSolidBrush.Create(ToArgb(Fill));
      try
        Graphics.FillPath(Brush, Path);
      finally
        Brush.Free;
      end;

      const Pen = TGPPen.Create(ToArgb(Border), 1);
      try
        Graphics.DrawPath(Pen, Path);
      finally
        Pen.Free;
      end;
    finally
      Path.Free;
    end;
  finally
    Graphics.Free;
  end;
end;

class function TFluentTheme.CreateRoundPath(const Bounds: TRect; const Radius: Integer): TGPGraphicsPath;
begin
  const Left: Single     = Bounds.Left + 0.5;
  const Top: Single      = Bounds.Top + 0.5;
  const Right: Single    = Bounds.Right - 1.5;
  const Bottom: Single   = Bounds.Bottom - 1.5;
  const Diameter: Single = Radius * 2;

  Result := TGPGraphicsPath.Create;
  Result.AddArc(Left, Top, Diameter, Diameter, 180, 90);
  Result.AddArc(Right - Diameter, Top, Diameter, Diameter, 270, 90);
  Result.AddArc(Right - Diameter, Bottom - Diameter, Diameter, Diameter, 0, 90);
  Result.AddArc(Left, Bottom - Diameter, Diameter, Diameter, 90, 90);
  Result.CloseFigure;
end;

class function TFluentTheme.ToArgb(const Color: TColor): Cardinal;
begin
  const Rgb = ColorToRGB(Color);
  Result := MakeColor(GetRValue(Rgb), GetGValue(Rgb), GetBValue(Rgb));
end;

class procedure TFluentTheme.SetFont(const Canvas: TCanvas; const PixelsPerInch: Integer; const Name: string; const Size: Integer; const Style: TFontStyles; const Color: TColor);
begin
  Canvas.Font.PixelsPerInch := PixelsPerInch;
  Canvas.Font.Name          := Name;
  Canvas.Font.Size          := Size;
  Canvas.Font.Style         := Style;
  Canvas.Font.Color         := Color;
  Canvas.Font.Quality       := TFontQuality.fqDefault;
  if Name = FontIcons then
    Canvas.Font.Quality := TFontQuality.fqAntialiased;
end;

class procedure TFluentTheme.DrawTextIn(const Canvas: TCanvas; const Text: string; const Bounds: TRect; const Flags: Cardinal);
begin
  var TextBounds := Bounds;
  Canvas.Brush.Style := bsClear;
  Winapi.Windows.DrawText(Canvas.Handle, PChar(Text), -1, TextBounds, Flags or DT_NOPREFIX);
end;

end.
