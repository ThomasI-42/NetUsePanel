object FormNetUsePanel: TFormNetUsePanel
  Left = 0
  Top = 0
  Caption = 'NetUsePanel - Netzlaufwerke'
  ClientHeight = 860
  ClientWidth = 820
  Color = 15987699
  Constraints.MinHeight = 360
  Constraints.MinWidth = 560
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1710618
  Font.Height = -12
  Font.Name = 'Segoe UI Variable Text'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object PanelHeader: TPanel
    Left = 0
    Top = 0
    Width = 820
    Height = 64
    Align = alTop
    BevelOuter = bvNone
    Color = 15987699
    Padding.Right = 20
    ParentBackground = False
    ShowCaption = False
    TabOrder = 0
    object LabelTitle: TLabel
      AlignWithMargins = True
      Left = 24
      Top = 0
      Width = 147
      Height = 64
      Margins.Left = 24
      Margins.Top = 0
      Margins.Bottom = 0
      Align = alLeft
      Caption = 'Netzlaufwerke'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1710618
      Font.Height = -27
      Font.Name = 'Segoe UI Variable Display'
      Font.Style = [fsBold]
      ParentFont = False
      Layout = tlCenter
    end
  end
  object ScrollBoxDrives: TScrollBox
    Left = 0
    Top = 64
    Width = 820
    Height = 633
    VertScrollBar.Tracking = True
    Align = alClient
    BorderStyle = bsNone
    Color = 15987699
    ParentColor = False
    TabOrder = 1
  end
  object SplitterLog: TSplitter
    Left = 0
    Top = 697
    Width = 820
    Height = 6
    Cursor = crVSplit
    Align = alBottom
    Color = 15987699
    ParentColor = False
  end
  object MemoLog: TMemo
    Left = 0
    Top = 703
    Width = 820
    Height = 120
    BorderStyle = bsNone
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 6118749
    Font.Height = -12
    Font.Name = 'Segoe UI Variable Text'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 2
  end
  object TimerRefresh: TTimer
    Interval = 3000
    OnTimer = TimerRefreshTimer
    Left = 680
    Top = 72
  end
end
