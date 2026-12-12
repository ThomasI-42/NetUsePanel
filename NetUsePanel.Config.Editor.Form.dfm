object FormDriveEditor: TFormDriveEditor
  Left = 0
  Top = 0
  Caption = 'Netzlaufwerke bearbeiten'
  ClientHeight = 600
  ClientWidth = 1000
  Color = 15987699
  Constraints.MinHeight = 480
  Constraints.MinWidth = 900
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1710618
  Font.Height = -12
  Font.Name = 'Segoe UI Variable Text'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  TextHeight = 15
  object PanelGroups: TPanel
    AlignWithMargins = True
    Left = 24
    Top = 16
    Width = 260
    Height = 520
    Margins.Left = 24
    Margins.Top = 16
    Margins.Right = 6
    Margins.Bottom = 64
    Align = alLeft
    Caption = 'Gruppen'
    Padding.Left = 12
    Padding.Top = 52
    Padding.Right = 12
    Padding.Bottom = 12
    TabOrder = 0
    object ButtonGroupUp: TButton
      Left = 174
      Top = 10
      Width = 34
      Height = 30
      Hint = 'Gruppe nach oben'
      Anchors = [akTop, akRight]
      Caption = #59210
      ShowHint = True
      TabOrder = 0
      OnClick = ButtonGroupUpClick
    end
    object ButtonGroupDown: TButton
      Left = 212
      Top = 10
      Width = 34
      Height = 30
      Hint = 'Gruppe nach unten'
      Anchors = [akTop, akRight]
      Caption = #59211
      ShowHint = True
      TabOrder = 1
      OnClick = ButtonGroupDownClick
    end
    object ListGroups: TListBox
      Left = 12
      Top = 52
      Width = 236
      Height = 414
      Style = lbOwnerDrawFixed
      Align = alClient
      BorderStyle = bsNone
      ItemHeight = 34
      TabOrder = 2
      OnClick = ListGroupsClick
      OnDblClick = ButtonGroupRenameClick
      OnDragDrop = ListGroupsDragDrop
      OnDragOver = ListGroupsDragOver
      OnDrawItem = ListGroupsDrawItem
      OnMouseDown = ListMouseDown
    end
    object FlowGroupActions: TFlowPanel
      Left = 12
      Top = 466
      Width = 236
      Height = 42
      Align = alBottom
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 3
      object ButtonGroupAdd: TButton
        AlignWithMargins = True
        Left = 0
        Top = 8
        Width = 56
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 6
        Margins.Bottom = 0
        Caption = 'Neu'
        TabOrder = 0
        OnClick = ButtonGroupAddClick
      end
      object ButtonGroupRename: TButton
        AlignWithMargins = True
        Left = 62
        Top = 8
        Width = 92
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 6
        Margins.Bottom = 0
        Caption = 'Umbenennen'
        TabOrder = 1
        OnClick = ButtonGroupRenameClick
      end
      object ButtonGroupDelete: TButton
        AlignWithMargins = True
        Left = 160
        Top = 8
        Width = 68
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 0
        Margins.Bottom = 0
        Caption = 'L'#246'schen'
        TabOrder = 2
        OnClick = ButtonGroupDeleteClick
      end
    end
  end
  object PanelDrives: TPanel
    AlignWithMargins = True
    Left = 296
    Top = 16
    Width = 340
    Height = 520
    Margins.Left = 6
    Margins.Top = 16
    Margins.Right = 6
    Margins.Bottom = 64
    Align = alLeft
    Caption = 'Laufwerke'
    Padding.Left = 12
    Padding.Top = 52
    Padding.Right = 12
    Padding.Bottom = 12
    TabOrder = 1
    object ButtonDriveUp: TButton
      Left = 254
      Top = 10
      Width = 34
      Height = 30
      Hint = 'Laufwerk nach oben'
      Anchors = [akTop, akRight]
      Caption = #59210
      ShowHint = True
      TabOrder = 0
      OnClick = ButtonDriveUpClick
    end
    object ButtonDriveDown: TButton
      Left = 292
      Top = 10
      Width = 34
      Height = 30
      Hint = 'Laufwerk nach unten'
      Anchors = [akTop, akRight]
      Caption = #59211
      ShowHint = True
      TabOrder = 1
      OnClick = ButtonDriveDownClick
    end
    object ListDrives: TListBox
      Left = 12
      Top = 52
      Width = 316
      Height = 414
      Style = lbOwnerDrawFixed
      Align = alClient
      BorderStyle = bsNone
      ItemHeight = 46
      TabOrder = 2
      OnClick = ListDrivesClick
      OnDragDrop = ListDrivesDragDrop
      OnDragOver = ListDrivesDragOver
      OnDrawItem = ListDrivesDrawItem
      OnMouseDown = ListMouseDown
    end
    object FlowDriveActions: TFlowPanel
      Left = 12
      Top = 466
      Width = 316
      Height = 42
      Align = alBottom
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 3
      object ButtonDriveAdd: TButton
        AlignWithMargins = True
        Left = 0
        Top = 8
        Width = 56
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 6
        Margins.Bottom = 0
        Caption = 'Neu'
        TabOrder = 0
        OnClick = ButtonDriveAddClick
      end
      object ButtonDriveDuplicate: TButton
        AlignWithMargins = True
        Left = 62
        Top = 8
        Width = 92
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 6
        Margins.Bottom = 0
        Caption = 'Duplizieren'
        TabOrder = 1
        OnClick = ButtonDriveDuplicateClick
      end
      object ButtonDriveDelete: TButton
        AlignWithMargins = True
        Left = 160
        Top = 8
        Width = 68
        Height = 30
        Margins.Left = 0
        Margins.Top = 8
        Margins.Right = 0
        Margins.Bottom = 0
        Caption = 'L'#246'schen'
        TabOrder = 2
        OnClick = ButtonDriveDeleteClick
      end
    end
  end
  object PanelDetails: TPanel
    AlignWithMargins = True
    Left = 648
    Top = 16
    Width = 328
    Height = 520
    Margins.Left = 6
    Margins.Top = 16
    Margins.Right = 24
    Margins.Bottom = 64
    Align = alClient
    Caption = 'Eigenschaften'
    TabOrder = 2
    object LabelLetter: TLabel
      Left = 16
      Top = 56
      Width = 108
      Height = 15
      Caption = 'Laufwerksbuchstabe'
    end
    object LabelPath: TLabel
      Left = 16
      Top = 112
      Width = 59
      Height = 15
      Caption = 'Pfad (UNC)'
    end
    object LabelUser: TLabel
      Left = 16
      Top = 168
      Width = 49
      Height = 15
      Caption = 'Benutzer'
    end
    object LabelCaption: TLabel
      Left = 16
      Top = 224
      Width = 67
      Height = 15
      Caption = 'Beschriftung'
    end
    object LabelGroup: TLabel
      Left = 16
      Top = 280
      Width = 39
      Height = 15
      Caption = 'Gruppe'
    end
    object LabelPasswordInfo: TLabel
      Left = 16
      Top = 380
      Width = 296
      Height = 64
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption =
        'Passw'#246'rter werden hier nicht gespeichert. Beim ersten Verbinde' +
        'n fragt Windows nach; mit "Anmeldedaten speichern" liegen sie ver' +
        'schl'#252'sselt in der Windows-Anmeldeinformationsverwaltung.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 6118749
      Font.Height = -11
      Font.Name = 'Segoe UI Variable Text'
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
    object ComboLetter: TComboBox
      Left = 16
      Top = 76
      Width = 90
      Height = 23
      Style = csDropDownList
      DropDownCount = 26
      TabOrder = 0
      OnChange = DetailChanged
    end
    object EditPath: TEdit
      Left = 16
      Top = 132
      Width = 296
      Height = 23
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 1
      TextHint = '\\server\freigabe'
      OnChange = DetailChanged
    end
    object EditUser: TEdit
      Left = 16
      Top = 188
      Width = 296
      Height = 23
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 2
      TextHint = 'server\benutzer'
      OnChange = DetailChanged
    end
    object EditCaption: TEdit
      Left = 16
      Top = 244
      Width = 296
      Height = 23
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 3
      OnChange = DetailChanged
    end
    object ComboGroup: TComboBox
      Left = 16
      Top = 300
      Width = 296
      Height = 23
      Style = csDropDownList
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 4
      OnChange = ComboGroupChange
    end
    object CheckConnectWithGroup: TCheckBox
      Left = 16
      Top = 340
      Width = 296
      Height = 20
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Bei "Alle verbinden" mitverbinden'
      TabOrder = 5
      OnClick = DetailChanged
    end
  end
  object ButtonOpenIni: TButton
    Left = 24
    Top = 552
    Width = 160
    Height = 32
    Anchors = [akLeft, akBottom]
    Caption = 'INI im Editor '#246'ffnen'
    TabOrder = 3
    OnClick = ButtonOpenIniClick
  end
  object ButtonSave: TButton
    Left = 748
    Top = 552
    Width = 110
    Height = 32
    Anchors = [akRight, akBottom]
    Caption = 'Speichern'
    TabOrder = 4
    OnClick = ButtonSaveClick
  end
  object ButtonCancel: TButton
    Left = 866
    Top = 552
    Width = 110
    Height = 32
    Anchors = [akRight, akBottom]
    Caption = 'Abbrechen'
    ModalResult = 2
    TabOrder = 5
  end
end
