using Toybox.Application;

class VariableIndexFieldApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new VariableIndexFieldView()];
    }
}
