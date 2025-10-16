unit FormAnimatedFullDetails;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Math, Vcl.Mask, System.RegularExpressions;

type
  TFormAnimatedFullDetails = class(TForm)
    pnlMain: TPanel;
    pnlAddress: TPanel;
    tmrTransition: TTimer;
    cmbCounty, cmbCountry: TComboBox;
    pnlTop: TPanel;
    rgDetailsMode: TRadioGroup;
    leName, leAddr1, leAddr2, leAddr3,
    leLandline, leMobile, leCountyText: TLabeledEdit;
    lblCounty, lblCountry: TLabel;
    pnlBottom: TPanel;
    btnOK: TButton;
    Button2: TButton;
    procedure FormCreate(Sender: TObject);
    procedure tmrTransitionTimer(Sender: TObject);
    procedure cmbCountryChange(Sender: TObject);
    procedure rgDetailsModeClick(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    FTargetHeight: Integer;
    FStep: Integer;
    FBaseLandlineTop, FBaseMobileTop: Integer;
    procedure StartTransition(Expand: Boolean);
    procedure UpdateFieldPositions;
    procedure LoadCountries;
    procedure SetAllInputsVisible(const AVisible: Boolean);
    function ValidateAllFields: Boolean;
    procedure ValidateVisibleInputs ;
  end;

var
  FormAnimatedFullDetail: TFormAnimatedFullDetails;

implementation

{$R *.dfm}

function IsValidLabeledEdit(const AEdit: TLabeledEdit): Boolean;
var
  L: Integer;
begin
  L := Length(Trim(AEdit.Text));
  Result := (L >= 2) and (L <= 80);
end;

// Detailed validation with error message
function ValidateNameField(const AValue: string; out AError: string): Boolean;
const
  // Allow A–Z, a–z, 0–9, hyphen, apostrophe, and space
  VALID_PATTERN = '^[A-Za-z0-9''\- ]+$';
var
  LText: string;
begin
  AError := '';
  LText := Trim(AValue);

  // Rule 1: Mandatory
  if LText = '' then
  begin
    AError := 'This field is mandatory.';
    Exit(False);
  end;

  // Rule 2: Minimum 2, Maximum 80 characters
  if (Length(LText) < 2) or (Length(LText) > 80) then
  begin
    AError := 'Length must be between 2 and 80 characters.';
    Exit(False);
  end;

  // Rule 3: Permitted characters only
  if not TRegEx.IsMatch(LText, VALID_PATTERN) then
  begin
    AError := 'Only A–Z, a–z, 0–9, hyphen (-), apostrophe ('') and spaces are allowed.';
    Exit(False);
  end;

  // Passed all checks
  Result := True;
end;

// Simple true/false check (no error details)
function IsValidNameField(const AValue: string): Boolean;
var lout : string;
begin
  Result := ValidateNameField(AValue, {out} lout);
end;

function NormalizePhone(const AValue: string): string;
begin
  Result := AValue.Trim;
  // remove allowed special chars
  Result := StringReplace(Result, ' ', '', [rfReplaceAll]);
  Result := StringReplace(Result, '(', '', [rfReplaceAll]);
  Result := StringReplace(Result, ')', '', [rfReplaceAll]);
  Result := StringReplace(Result, '+', '', [rfReplaceAll]);
  Result := StringReplace(Result, '-', '', [rfReplaceAll]);
  Result := StringReplace(Result, '.', '', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '', [rfReplaceAll]);
end;

// Helper: check if string contains ascending consecutive digits at start (0123456 etc.)
function HasAscendingSequenceAtStart(const Digits: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if Length(Digits) < 7 then
    Exit;
  for I := 1 to Length(Digits) - 6 do
  begin
    if Copy(Digits, I, 7) = '0123456' then
      Exit(True);
  end;
end;

// Helper: check repeated same digit at beginning
function HasRepeatedDigitAtStart(const Digits: string): Boolean;
var
  I, Count: Integer;
  Prev: Char;
begin
  Result := False;
  if Digits = '' then Exit;

  Prev := Digits[1];
  Count := 1;

  for I := 2 to Length(Digits) do
  begin
    if Digits[I] = Prev then
    begin
      Inc(Count);
      if Count >= 7 then
        Exit(True);
    end
    else
    begin
      Prev := Digits[I];
      Count := 1;
    end;
  end;
end;

// ===================== LANDLINE ======================
function IsValidLandline(const AValue: string): Boolean;
var
  Digits: string;
begin
  Result := False;

  if AValue.Trim = '' then Exit;

  // Normalize
  Digits := NormalizePhone(AValue);

  // 1 must be digits only after cleaning
  if not TRegEx.IsMatch(Digits, '^\d+$') then Exit;

  // 2 length 7–15
  if (Length(Digits) < 7) or (Length(Digits) > 15) then Exit;

  // 3 cannot start with 003538, +3538, or 08
  if (Digits.StartsWith('003538')) or (Digits.StartsWith('3538')) or (Digits.StartsWith('08')) then Exit;

  // 4 cannot have 7 repeated digits at start
  if HasRepeatedDigitAtStart(Digits) then Exit;

  // 5 cannot have ascending sequence at start
  if HasAscendingSequenceAtStart(Digits) then Exit;

  // passed all checks
  Result := True;
end;

// ===================== MOBILE ======================
function IsValidMobile(const AValue: string): Boolean;
var
  Digits: string;
begin
  Result := False;

  if AValue.Trim = '' then Exit;

  // Normalize
  Digits := NormalizePhone(AValue);

  // 1 digits only
  if not TRegEx.IsMatch(Digits, '^\d+$') then Exit;

  // 2 length 7–12
  if (Length(Digits) < 7) or (Length(Digits) > 12) then Exit;

  // 3 cannot have 7 repeated digits at start
  if HasRepeatedDigitAtStart(Digits) then Exit;

  // 4 cannot have ascending sequence at start
  if HasAscendingSequenceAtStart(Digits) then Exit;

  // passed all checks
  Result := True;
end;

procedure HighlightInvalid(Control: TWinControl; const IsInvalid: Boolean);
begin
  if IsInvalid then
    Control.Parent.IsLightStyleColor($00CCCCFF) // light red border
  else
    Control.Parent.IsLightStyleColor(clBtnFace);
end;

function ValidateMandatoryField(Edit: TLabeledEdit; out AError: string): Boolean;
begin
  AError := '';
  Result := Trim(Edit.Text) <> '';
  if not Result then
    AError := Format('%s is required.', [Edit.EditLabel.Caption]);
end;

procedure TFormAnimatedFullDetails.FormCreate(Sender: TObject);
begin
  Caption := 'Full Details Expand/Collapse Demo (TLabeledEdit)';
  Width := 420;
  Height := 460;
  DoubleBuffered := True;

  pnlMain.BevelOuter := bvNone;
  pnlMain.Color := $00F8F8FF;

  pnlAddress.BevelOuter := bvNone;
  pnlAddress.Color := $00FFF8F8;
  pnlAddress.Height := 0;

  // Save original positions
  FBaseLandlineTop := leLandline.Top;
  FBaseMobileTop := leMobile.Top;

  // Setup timer
  tmrTransition.Interval := 15;
  tmrTransition.Enabled := False;

  // Populate countries
  LoadCountries;

  // Default to UK
  cmbCountry.ItemIndex := cmbCountry.Items.IndexOf('United Kingdom');
  cmbCountryChange(nil); // apply visibility rules

  // Populate UK counties
  cmbCounty.Items.AddStrings([
    'Bedfordshire', 'Berkshire', 'Buckinghamshire', 'Cambridgeshire', 'Cheshire',
    'Cornwall', 'Cumbria', 'Derbyshire', 'Devon', 'Dorset', 'Durham',
    'Essex', 'Gloucestershire', 'Hampshire', 'Kent', 'Lancashire',
    'Leicestershire', 'Lincolnshire', 'Norfolk', 'Northamptonshire',
    'Nottinghamshire', 'Oxfordshire', 'Somerset', 'Staffordshire',
    'Suffolk', 'Surrey', 'Sussex', 'Warwickshire', 'Wiltshire', 'Yorkshire'
  ]);

  // Initialize visibility
  cmbCounty.Visible := True;
  leCountyText.Visible := False;
  SetAllInputsVisible(False);
end;

procedure TFormAnimatedFullDetails.SetAllInputsVisible(const AVisible: Boolean);
  procedure ProcessControls(AParent: TWinControl);
  var
    I: Integer;
  begin
    for I := 0 to AParent.ControlCount - 1 do
    begin
      if AParent.Controls[I] is TLabeledEdit then
        TLabeledEdit(AParent.Controls[I]).Visible := AVisible
      else if AParent.Controls[I] is TComboBox then
        TComboBox(AParent.Controls[I]).Visible := AVisible
      else if AParent.Controls[I] is TWinControl then
        ProcessControls(TWinControl(AParent.Controls[I]));
    end;
  end;
begin
  ProcessControls(Self);
end;

procedure TFormAnimatedFullDetails.LoadCountries;
begin
  cmbCountry.Items.BeginUpdate;
  try
    cmbCountry.Items.Clear;
    cmbCountry.Items.AddStrings([
      'United Kingdom',
      'United States',
      'Canada',
      'France',
      'Germany',
      'Spain',
      'Italy',
      'Portugal',
      'Netherlands',
      'Belgium',
      'Ireland',
      'Switzerland',
      'Sweden',
      'Norway',
      'Denmark',
      'Finland',
      'Poland',
      'Czech Republic',
      'Australia',
      'New Zealand',
      'India',
      'China',
      'Japan',
      'Brazil',
      'South Africa'
    ]);
  finally
    cmbCountry.Items.EndUpdate;
  end;
end;

procedure TFormAnimatedFullDetails.rgDetailsModeClick(Sender: TObject);
begin
  case rgDetailsMode.ItemIndex of
    -1:
      SetAllInputsVisible(False); // nothing selected
    0: // Quick Details
      begin
        SetAllInputsVisible(True);
        StartTransition(True);
      end;
    1: // Full Details
      begin
        SetAllInputsVisible(True);
        StartTransition(False);
      end;
  end;
end;

procedure TFormAnimatedFullDetails.btnOKClick(Sender: TObject);
begin
  if ValidateAllFields then
    ShowMessage('All mandatory fields (including phone) are valid!');
end;

procedure TFormAnimatedFullDetails.Button2Click(Sender: TObject);
begin
  ValidateVisibleInputs;
end;

procedure TFormAnimatedFullDetails.cmbCountryChange(Sender: TObject);
var
  IsUK: Boolean;
begin
  IsUK := SameText(cmbCountry.Text, 'United Kingdom');

  cmbCounty.Visible := IsUK;
  lblCounty.Visible := True;

  if IsUK then
    leCountyText.Visible := False
  else
  begin
    leCountyText.Visible := True;
    leCountyText.BringToFront;
  end;
end;

procedure TFormAnimatedFullDetails.StartTransition(Expand: Boolean);
begin
  if Expand then
  begin
    FTargetHeight := 120;
    FStep := 2;
  end
  else
  begin
    FTargetHeight := 0;
    FStep := -2;
  end;

  tmrTransition.Enabled := True;
end;

procedure TFormAnimatedFullDetails.UpdateFieldPositions;
begin
  leLandline.Top := FBaseLandlineTop - (190 - pnlAddress.Height);
  leMobile.Top := FBaseMobileTop - (190 - pnlAddress.Height);
end;

function TFormAnimatedFullDetails.ValidateAllFields: Boolean;
var
  ErrList: TStringList;
  Err: string;
  FirstInvalid: TWinControl;
  PhoneText: string;
begin
  Result := False;
  FirstInvalid := nil;
  ErrList := TStringList.Create;
  try
    // ---- 1 Validate mandatory TLabeledEdits ----
    if not ValidateMandatoryField(leName, Err) then
    begin
      HighlightInvalid(leName, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := leName;
    end
      else HighlightInvalid(leName, False);

    if not ValidateMandatoryField(leAddr1, Err) then
    begin
      HighlightInvalid(leAddr1, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := leAddr1;
    end else HighlightInvalid(leAddr1, False);

    if not ValidateMandatoryField(leAddr2, Err) then
    begin
      HighlightInvalid(leAddr2, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := leAddr2;
    end else HighlightInvalid(leAddr2, False);

 {   if not ValidateMandatoryField(edtEmail, Err) then
    begin
      HighlightInvalid(edtEmail, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := edtEmail;
    end else HighlightInvalid(edtEmail, False);

    if not ValidateMandatoryField(edtCity, Err) then
    begin
      HighlightInvalid(edtCity, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := edtCity;
    end else HighlightInvalid(edtCity, False);

    if not ValidateMandatoryField(edtPostalCode, Err) then
    begin
      HighlightInvalid(edtPostalCode, True);
      ErrList.Add(Err);
      if not Assigned(FirstInvalid) then FirstInvalid := edtPostalCode;
    end else HighlightInvalid(edtPostalCode, False);  }

    // ---- 2 Phone number validation ----
    PhoneText := Trim(leLandline.Text);
    if PhoneText = '' then
    begin
      HighlightInvalid(leLandline, True);
      ErrList.Add('Phone number is required.');
      if not Assigned(FirstInvalid) then FirstInvalid := leLandline;
    end
    else
    begin
      // Choose rule based on Country
      if SameText(cmbCountry.Text, 'United Kingdom') then
      begin
        if not IsValidLandline(PhoneText) then
        begin
          HighlightInvalid(leLandline, True);
          ErrList.Add('Invalid UK landline number format.');
          if not Assigned(FirstInvalid) then FirstInvalid := leLandline;
        end
        else
          HighlightInvalid(leLandline, False);
      end
      else
      begin
        if not IsValidMobile(PhoneText) then
        begin
          HighlightInvalid(leMobile, True);
          ErrList.Add('Invalid mobile/foreign phone number format.');
          if not Assigned(FirstInvalid) then FirstInvalid := leMobile;
        end
        else
          HighlightInvalid(leMobile, False);
      end;
    end;

    // ---- 3 Country Combo ----
    if (cmbCountry.ItemIndex < 0) or (Trim(cmbCountry.Text) = '') then
    begin
      HighlightInvalid(cmbCountry, True);
      ErrList.Add('Country must be selected.');
      if not Assigned(FirstInvalid) then FirstInvalid := cmbCountry;
    end else HighlightInvalid(cmbCountry, False);

    // ---- 4 County logic ----
    if SameText(cmbCountry.Text, 'United Kingdom') then
    begin
      if (cmbCounty.ItemIndex < 0) or (Trim(cmbCounty.Text) = '') then
      begin
        HighlightInvalid(cmbCounty, True);
        ErrList.Add('County must be selected for United Kingdom.');
        if not Assigned(FirstInvalid) then FirstInvalid := cmbCounty;
      end
      else
        HighlightInvalid(cmbCounty, False);
    end
    else
    begin
      if Trim(leCountyText.Text) = '' then
      begin
        HighlightInvalid(leCountyText, True);
        ErrList.Add('County/Region is required for non-UK countries.');
        if not Assigned(FirstInvalid) then FirstInvalid := leCountyText;
      end
      else
        HighlightInvalid(leCountyText, False);
    end;

    // ---- 5 Show all collected errors ----
    if ErrList.Count > 0 then
    begin
      ShowMessage('Please correct the following:' + sLineBreak + sLineBreak + ErrList.Text);
      if Assigned(FirstInvalid) then
        FirstInvalid.SetFocus;
      Exit(False);
    end;

    // All fields valid
    Result := True;
  finally
    ErrList.Free;
  end;
end;

procedure TFormAnimatedFullDetails.ValidateVisibleInputs;
var
  I: Integer;
  Edit: TLabeledEdit;
  Combo: TComboBox;
  TextValue: string;
  InvalidList: TStringList;
  FirstInvalid: TWinControl;
begin
  InvalidList := TStringList.Create;
  FirstInvalid := nil;
  try
    for I := 0 to ComponentCount - 1 do
    begin
      // 🟦 TLabeledEdit validation
      if (Components[I] is TLabeledEdit) then
      begin
        Edit := TLabeledEdit(Components[I]);
        if not Edit.Visible then
          Continue;

        TextValue := Trim(Edit.Text);
        if (Length(TextValue) < 2) or (Length(TextValue) > 80) then
        begin
          InvalidList.Add(Edit.EditLabel.Caption + ' (must be 2–80 chars)');
          Edit.Color := $00D8B0B0; // light red highlight
          if not Assigned(FirstInvalid) then
            FirstInvalid := Edit;
        end
        else
          Edit.Color := clWindow; // restore normal color
      end

      // 🟨 TComboBox validation
      else if (Components[I] is TComboBox) then
      begin
        Combo := TComboBox(Components[I]);
        if not Combo.Visible then
          Continue;

        TextValue := Trim(Combo.Text);
        if TextValue = '' then
        begin
          InvalidList.Add(Combo.Name + ' (selection required)');
          Combo.Color := $00D8B0B0;
          if not Assigned(FirstInvalid) then
            FirstInvalid := Combo;
        end
        else
          Combo.Color := clWindow;
      end;
    end;

    // 🧠 Show message & focus first invalid
    if InvalidList.Count > 0 then
    begin
      ShowMessage('Please correct the following visible fields:' + sLineBreak +
                  InvalidList.Text);
      if Assigned(FirstInvalid) then
        FirstInvalid.SetFocus;
    end
    else
      ShowMessage('All visible fields are valid.');
  finally
    InvalidList.Free;
  end;
end;


procedure TFormAnimatedFullDetails.tmrTransitionTimer(Sender: TObject);
begin
  pnlAddress.Height := pnlAddress.Height + FStep;

  if (FStep > 0) and (pnlAddress.Height >= FTargetHeight) then
  begin
    pnlAddress.Height := FTargetHeight;
    tmrTransition.Enabled := False;
  end
  else if (FStep < 0) and (pnlAddress.Height <= FTargetHeight) then
  begin
    pnlAddress.Height := FTargetHeight;
    tmrTransition.Enabled := False;
  end;

  UpdateFieldPositions;
end;

end.
