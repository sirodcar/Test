object FormAnimatedFullDetails: TFormAnimatedFullDetails
  Left = 0
  Top = 0
  Caption = 'Full Details Expand/Collapse Demo (TLabeledEdit)'
  ClientHeight = 440
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 13
  object pnlMain: TPanel
    Left = 24
    Top = 50
    Width = 360
    Height = 300
    BevelOuter = bvNone
    Color = 16250871
    TabOrder = 0
    object leName: TLabeledEdit
      Left = 80
      Top = 6
      Width = 200
      Height = 21
      EditLabel.Width = 29
      EditLabel.Height = 21
      EditLabel.Caption = 'Name'
      LabelPosition = lpLeft
      TabOrder = 0
      Text = ''
    end
    object pnlAddress: TPanel
      Left = 0
      Top = 30
      Width = 360
      Height = 1
      BevelOuter = bvNone
      Color = 16775920
      TabOrder = 1
      object lblCounty: TLabel
        Left = 8
        Top = 74
        Width = 40
        Height = 13
        Caption = 'County:'
      end
      object lblCountry: TLabel
        Left = 8
        Top = 97
        Width = 44
        Height = 13
        Caption = 'Country:'
      end
      object leAddr1: TLabeledEdit
        Left = 80
        Top = 0
        Width = 200
        Height = 21
        EditLabel.Width = 50
        EditLabel.Height = 21
        EditLabel.Caption = 'Address 1'
        LabelPosition = lpLeft
        TabOrder = 0
        Text = ''
      end
      object leAddr2: TLabeledEdit
        Left = 80
        Top = 24
        Width = 200
        Height = 21
        EditLabel.Width = 50
        EditLabel.Height = 21
        EditLabel.Caption = 'Address 2'
        LabelPosition = lpLeft
        TabOrder = 1
        Text = ''
      end
      object leAddr3: TLabeledEdit
        Left = 80
        Top = 48
        Width = 200
        Height = 21
        EditLabel.Width = 50
        EditLabel.Height = 21
        EditLabel.Caption = 'Address 3'
        LabelPosition = lpLeft
        TabOrder = 2
        Text = ''
      end
      object cmbCounty: TComboBox
        Left = 80
        Top = 71
        Width = 200
        Height = 21
        TabOrder = 3
      end
      object cmbCountry: TComboBox
        Left = 80
        Top = 94
        Width = 200
        Height = 21
        TabOrder = 4
        OnChange = cmbCountryChange
      end
      object leCountyText: TLabeledEdit
        Left = 80
        Top = 71
        Width = 200
        Height = 21
        EditLabel.Width = 65
        EditLabel.Height = 21
        EditLabel.Caption = 'County (Text)'
        LabelPosition = lpLeft
        TabOrder = 5
        Text = ''
        Visible = False
      end
    end
    object leLandline: TLabeledEdit
      Left = 80
      Top = 218
      Width = 200
      Height = 21
      EditLabel.Width = 44
      EditLabel.Height = 21
      EditLabel.Caption = 'Landline'
      LabelPosition = lpLeft
      TabOrder = 2
      Text = ''
    end
    object leMobile: TLabeledEdit
      Left = 80
      Top = 241
      Width = 200
      Height = 21
      EditLabel.Width = 36
      EditLabel.Height = 21
      EditLabel.Caption = 'Mobile'
      LabelPosition = lpLeft
      TabOrder = 3
      Text = ''
    end
  end
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 420
    Height = 44
    Align = alTop
    TabOrder = 1
    object rgDetailsMode: TRadioGroup
      Left = 1
      Top = 1
      Width = 418
      Height = 42
      Align = alClient
      Caption = 'Details Mode'
      Columns = 2
      Items.Strings = (
        'Full Details'
        'Quick Details')
      TabOrder = 0
      OnClick = rgDetailsModeClick
    end
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 399
    Width = 420
    Height = 41
    Align = alBottom
    TabOrder = 2
    ExplicitLeft = 136
    ExplicitTop = 392
    ExplicitWidth = 185
    object btnOK: TButton
      Left = 104
      Top = 8
      Width = 75
      Height = 25
      Caption = 'Ok'
      TabOrder = 0
      OnClick = btnOKClick
    end
    object Button2: TButton
      Left = 200
      Top = 8
      Width = 75
      Height = 25
      Caption = 'Button2'
      TabOrder = 1
      OnClick = Button2Click
    end
  end
  object tmrTransition: TTimer
    Enabled = False
    Interval = 15
    OnTimer = tmrTransitionTimer
    Left = 320
    Top = 400
  end
end
