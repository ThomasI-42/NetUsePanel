program NetUsePanel;

uses
  Vcl.Forms,
  NetUse.Drive in 'NetUse.Drive.pas',
  NetUse.Drive.Config in 'NetUse.Drive.Config.pas',
  NetUse.Connection in 'NetUse.Connection.pas',
  NetUsePanel.Ui.Theme in 'NetUsePanel.Ui.Theme.pas',
  NetUsePanel.Ui.Card in 'NetUsePanel.Ui.Card.pas',
  NetUsePanel.Ui.FluentButton in 'NetUsePanel.Ui.FluentButton.pas',
  NetUsePanel.Ui.DriveTile in 'NetUsePanel.Ui.DriveTile.pas',
  NetUsePanel.Ui.WindowPlacement in 'NetUsePanel.Ui.WindowPlacement.pas',
  NetUse.Drive.Group in 'NetUse.Drive.Group.pas',
  NetUse.ArrayReorder in 'NetUse.ArrayReorder.pas',
  NetUsePanel.Config.Editor.Form in 'NetUsePanel.Config.Editor.Form.pas' {FormDriveEditor},
  NetUsePanel.Main.Form in 'NetUsePanel.Main.Form.pas' {FormNetUsePanel};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'NetUsePanel';
  Application.CreateForm(TFormNetUsePanel, FormNetUsePanel);
  Application.Run;
end.
