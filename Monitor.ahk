; =================================================================================================== ;
; AutoHotkey V2.0 Wrapper for Monitor Configuration WinAPI Functions (DDC/CI)
; Based on: 348bestbox/tigerlily-dev Monitor-Configuration-Class
; License: The Unlicense (https://unlicense.org)
; =================================================================================================== ;

class Monitor {

; ===== PUBLIC METHODS ============================================================================== ;

 ; ===== GET METHODS ===== ;

 GetInfo() => this.EnumDisplayMonitors()

 GetBrightness(Display := "") => this.GetSetting("GetMonitorBrightness", Display)

 GetContrast(Display := "") => this.GetSetting("GetMonitorContrast", Display)

 GetGammaRamp(Display := "") => this.GammaSetting("GetDeviceGammaRamp", , , , Display)

 GetRedDrive(Display := "") => this.GetSetting("GetMonitorRedDrive", Display)
 GetGreenDrive(Display := "") => this.GetSetting("GetMonitorGreenDrive", Display)
 GetBlueDrive(Display := "") => this.GetSetting("GetMonitorBlueDrive", Display)
 GetRedGain(Display := "") => this.GetSetting("GetMonitorRedGain", Display)
 GetGreenGain(Display := "") => this.GetSetting("GetMonitorGreenGain", Display)
 GetBlueGain(Display := "") => this.GetSetting("GetMonitorBlueGain", Display)
 GetDisplayAreaWidth(Display := "") => this.GetSetting("GetMonitorDisplayAreaWidth", Display)
 GetDisplayAreaHeight(Display := "") => this.GetSetting("GetMonitorDisplayAreaHeight", Display)
 GetDisplayAreaPositionHorizontal(Display := "") => this.GetSetting("GetMonitorDisplayAreaPositionHorizontal", Display)
 GetDisplayAreaPositionVertical(Display := "") => this.GetSetting("GetMonitorDisplayAreaPositionVertical", Display)
 GetVCPFeatureAndReply(VCPCode, Display := "") => this.GetSetting("GetVCPFeatureAndVCPFeatureReply", Display, VCPCode)
 GetSharpness(Display := "") => this.GetSetting("GetVCPFeatureAndVCPFeatureReply", Display, 0x87)["Current"]
 CapabilitiesRequestAndCapabilitiesReply(Display := "") => this.GetSetting("MonitorCapabilitiesRequestAndCapabilitiesReply", Display)
 GetCapabilitiesStringLength(Display := "") => this.GetSetting("GetMonitorCapabilitiesStringLength", Display)

 GetCapabilities(Display := ""){
  static MC_CAPS := Map(
   0x00000000, "MC_CAPS_NONE",
   0x00000001, "MC_CAPS_MONITOR_TECHNOLOGY_TYPE",
   0x00000002, "MC_CAPS_BRIGHTNESS",
   0x00000004, "MC_CAPS_CONTRAST",
   0x00000008, "MC_CAPS_COLOR_TEMPERATURE",
   0x00000010, "MC_CAPS_RED_GREEN_BLUE_GAIN",
   0x00000020, "MC_CAPS_RED_GREEN_BLUE_DRIVE",
   0x00000040, "MC_CAPS_DEGAUSS",
   0x00000080, "MC_CAPS_DISPLAY_AREA_POSITION",
   0x00000100, "MC_CAPS_DISPLAY_AREA_SIZE",
   0x00000200, "MC_CAPS_RESTORE_FACTORY_DEFAULTS",
   0x00000400, "MC_CAPS_RESTORE_FACTORY_COLOR_DEFAULTS",
   0x00001000, "MC_RESTORE_FACTORY_DEFAULTS_ENABLES_MONITOR_SETTINGS")
  if (CapabilitiesFlags := this.GetSetting("GetMonitorCapabilities", Display)["MonitorCapabilities"]){
   SupportedCapabilities := []
   for FlagValue, FlagDescription in MC_CAPS
    if (CapabilitiesFlags & FlagValue)
     SupportedCapabilities.Push(FlagDescription)
   return SupportedCapabilities
  }
  throw Error("GetMonitorCapabilities failed")
 }

 GetSupportedColorTemperatures(Display := ""){
  static MC_SUPPORTED_COLOR_TEMPERATURE := Map(
   0x00000000, "No color temperatures are supported.",
   0x00000001, "4,000 K", 0x00000002, "5,000 K", 0x00000004, "6,500 K",
   0x00000008, "7,500 K", 0x00000010, "8,200 K", 0x00000020, "9,300 K",
   0x00000040, "10,000 K", 0x00000080, "11,500 K")
  if (ColorTemperatureFlags := this.GetSetting("GetMonitorCapabilities", Display)["SupportedColorTemperatures"]){
   arr := []
   for FlagValue, FlagDescription in MC_SUPPORTED_COLOR_TEMPERATURE
    if (ColorTemperatureFlags & FlagValue)
     arr.Push(FlagDescription)
   return arr
  }
  throw Error("GetSupportedColorTemperatures failed")
 }

 GetColorTemperature(Display := ""){
  static MC_COLOR_TEMPERATURE := Map(
   0x00000000, "Unknown", 0x00000001, "4,000 K", 0x00000002, "5,000 K",
   0x00000004, "6,500 K", 0x00000008, "7,500 K", 0x00000010, "8,200 K",
   0x00000020, "9,300 K", 0x00000040, "10,000 K", 0x00000080, "11,500 K")
  return MC_COLOR_TEMPERATURE[this.GetSetting("GetMonitorColorTemperature", Display)]
 }

 GetTechnologyType(Display := ""){
  static DISPLAY_TECHNOLOGY_TYPE := Map(
   0x00000000, "Shadow-mask CRT", 0x00000001, "Aperture-grill CRT",
   0x00000002, "TFT", 0x00000004, "LCOS", 0x00000008, "Plasma",
   0x00000010, "OLED", 0x00000020, "Electroluminescent",
   0x00000040, "MEMS", 0x00000080, "FED")
  return DISPLAY_TECHNOLOGY_TYPE[this.GetSetting("GetMonitorTechnologyType", Display)]
 }

 GetPowerMode(Display := ""){
  static PowerModes := Map(0x01, "On", 0x02, "Standby", 0x03, "Suspend", 0x04, "Off", 0x05, "PowerOff")
  return PowerModes[this.GetSetting("GetVCPFeatureAndVCPFeatureReply", Display, 0xD6)["Current"]]
 }

 ; ===== SET METHODS ===== ;

 SetBrightness(Brightness, Display := "") => this.SetSetting("SetMonitorBrightness", Brightness, Display)
 SetContrast(Contrast, Display := "") => this.SetSetting("SetMonitorContrast", Contrast, Display)
 SetGammaRamp(Red := 100, Green := 100, Blue := 100, Display := "") => this.GammaSetting("SetDeviceGammaRamp", Red, Green, Blue, Display)
 SetRedDrive(RedDrive, Display := "") => this.SetSetting("SetMonitorRedDrive", RedDrive, Display)
 SetGreenDrive(GreenDrive, Display := "") => this.SetSetting("SetMonitorGreenDrive", GreenDrive, Display)
 SetBlueDrive(BlueDrive, Display := "") => this.SetSetting("SetMonitorBlueDrive", BlueDrive, Display)
 SetRedGain(RedGain, Display := "") => this.SetSetting("SetMonitorRedGain", RedGain, Display)
 SetGreenGain(GreenGain, Display := "") => this.SetSetting("SetMonitorGreenGain", GreenGain, Display)
 SetBlueGain(BlueGain, Display := "") => this.SetSetting("SetMonitorBlueGain", BlueGain, Display)
 SetDisplayAreaWidth(DisplayAreaWidth, Display := "") => this.SetSetting("SetMonitorDisplayAreaWidth", DisplayAreaWidth, Display)
 SetDisplayAreaHeight(DisplayAreaHeight, Display := "") => this.SetSetting("SetMonitorDisplayAreaHeight", DisplayAreaHeight, Display)
 SetDisplayAreaPositionHorizontal(DisplayAreaPositionHorizontal, Display := "") => this.SetSetting("SetMonitorDisplayAreaPositionHorizontal", DisplayAreaPositionHorizontal, Display)
 SetDisplayAreaPositionVertical(DisplayAreaPositionVertical, Display := "") => this.SetSetting("SetMonitorDisplayAreaPositionVertical", DisplayAreaPositionVertical, Display)
 SetVCPFeature(VCPCode, NewValue, Display := "") => this.SetSetting("SetMonitorVCPFeature", VCPCode, Display, NewValue)
 SetSharpness(Sharpness, Display := "") => this.SetSetting("SetMonitorVCPFeature", 0x87, Display, Sharpness)

 SetColorTemperature(ColorTemperature, Display := ""){
  static MC_COLOR_TEMPERATURE := Map(0x00000000, "Unknown", 0x00000001, "4,000 K", 0x00000002, "5,000 K", 0x00000004, "6,500 K", 0x00000008, "7,500 K", 0x00000010, "8,200 K", 0x00000020, "9,300 K", 0x00000040, "10,000 K", 0x00000080, "11,500 K")
  return MC_COLOR_TEMPERATURE[this.SetSetting("SetMonitorColorTemperature", ColorTemperature, Display)]
 }

 SetPowerMode(PowerMode, Display := ""){
  static PowerModes := Map("On", 0x01, "Standby", 0x02, "Suspend", 0x03, "Off", 0x04, "PowerOff", 0x05)
  if (PowerModes.Has(PowerMode))
   if (this.SetSetting("SetMonitorVCPFeature", 0xD6, Display, PowerModes[PowerMode]))
    return PowerMode
  throw Error("Invalid PowerMode: " PowerMode)
 }

 ; ===== VOID METHODS ===== ;

 Degauss(Display := "") => this.VoidSetting("DegaussMonitor", Display)
 RestoreFactoryDefaults(Display := "") => this.VoidSetting("RestoreMonitorFactoryDefaults", Display)
 RestoreFactoryColorDefaults(Display := "") => this.VoidSetting("RestoreMonitorFactoryColorDefaults", Display)
 SaveCurrentSettings(Display := "") => this.VoidSetting("SaveCurrentMonitorSettings", Display)


; ===== PRIVATE METHODS ============================================================================= ;

 ; ===== CORE MONITOR METHODS ===== ;

 static GetMonitorInfo(hMonitor){
  MONITORINFOEX := Buffer(104)
  NumPut("uint", 104, MONITORINFOEX)
  if (DllCall("user32\GetMonitorInfo", "ptr", hMonitor, "ptr", MONITORINFOEX)){
   MONITORINFO := Map()
   MONITORINFO["Handle"] := hMonitor
   MONITORINFO["Name"] := StrGet(MONITORINFOEX.Ptr + 40, 32)
   MONITORINFO["Number"] := RegExReplace(MONITORINFO["Name"], ".*(\d+)$", "$1")
   MONITORINFO["Left"] := NumGet(MONITORINFOEX, 4, "int")
   MONITORINFO["Top"] := NumGet(MONITORINFOEX, 8, "int")
   MONITORINFO["Right"] := NumGet(MONITORINFOEX, 12, "int")
   MONITORINFO["Bottom"] := NumGet(MONITORINFOEX, 16, "int")
   MONITORINFO["WALeft"] := NumGet(MONITORINFOEX, 20, "int")
   MONITORINFO["WATop"] := NumGet(MONITORINFOEX, 24, "int")
   MONITORINFO["WARight"] := NumGet(MONITORINFOEX, 28, "int")
   MONITORINFO["WABottom"] := NumGet(MONITORINFOEX, 32, "int")
   MONITORINFO["Primary"] := NumGet(MONITORINFOEX, 36, "uint")
   return MONITORINFO
  }
  throw Error("GetMonitorInfo failed. Error: " A_LastError, -1)
 }

 EnumDisplayMonitors(hMonitor := ""){
  static DisplayMonitors := []
  if (!DisplayMonitors.Length){
   cb := CallbackCreate(MonitorEnumProc, , 4)
   try {
    if !(DllCall("user32\EnumDisplayMonitors", "ptr", 0, "ptr", 0, "ptr", cb, "ptr", ObjPtrAddRef(DisplayMonitors), "uint"))
     return false
   } finally
    CallbackFree(cb)
  }
  return DisplayMonitors
 }

 ; ===== HELPER METHODS ===== ;

 GetMonitorHandle(Display := "", hMonitor := 0, hWindow := 0){
  MonitorInfo := this.EnumDisplayMonitors()
  if (Display != ""){
   for i, Info in MonitorInfo {
    if (InStr(Info["Name"], String(Display))) {
     hMonitor := Info["Handle"]
     break
    }
   }
  }
  if (!hMonitor)
   hMonitor := DllCall("user32\MonitorFromWindow", "ptr", hWindow, "uint", 0x00000002, "ptr")
  return hMonitor
 }

 GetNumberOfPhysicalMonitorsFromHMONITOR(hMonitor, NumberOfPhysicalMonitors := 0){
  if (DllCall("dxva2\GetNumberOfPhysicalMonitorsFromHMONITOR", "ptr", hMonitor, "uint*", &NumberOfPhysicalMonitors))
   return NumberOfPhysicalMonitors
  return false
 }

 GetPhysicalMonitorsFromHMONITOR(hMonitor, PhysicalMonitorArraySize, &PHYSICAL_MONITOR){
  PHYSICAL_MONITOR := Buffer((A_PtrSize + 256) * PhysicalMonitorArraySize)
  if (DllCall("dxva2\GetPhysicalMonitorsFromHMONITOR", "ptr", hMonitor, "uint", PhysicalMonitorArraySize, "ptr", PHYSICAL_MONITOR))
   return NumGet(PHYSICAL_MONITOR, 0, "ptr")
  return false
 }

 DestroyPhysicalMonitors(PhysicalMonitorArraySize, &PHYSICAL_MONITOR){
  if (DllCall("dxva2\DestroyPhysicalMonitors", "uint", PhysicalMonitorArraySize, "ptr", PHYSICAL_MONITOR))
   return true
  return false
 }

 CreateDC(DisplayName){
  if (hDC := DllCall("gdi32\CreateDC", "str", DisplayName, "ptr", 0, "ptr", 0, "ptr", 0, "ptr"))
   return hDC
  return false
 }

 DeleteDC(hDC){
  if (DllCall("gdi32\DeleteDC", "ptr", hDC))
   return true
  return false
 }

 GetSetting(GetMethodName, Display := "", params*){
  if (hMonitor := this.GetMonitorHandle(Display)){
   PHYSICAL_MONITOR := ""
   PhysicalMonitors := this.GetNumberOfPhysicalMonitorsFromHMONITOR(hMonitor)
   hPhysicalMonitor := this.GetPhysicalMonitorsFromHMONITOR(hMonitor, PhysicalMonitors, &PHYSICAL_MONITOR)
   Setting := this.%GetMethodName%(hPhysicalMonitor, params*)
   this.DestroyPhysicalMonitors(PhysicalMonitors, &PHYSICAL_MONITOR)
   return Setting
  }
  throw Error("Unable to get handle to monitor. Error: " Format("0x{:X}", A_LastError))
 }

 SetSetting(SetMethodName, Setting, Display := "", params*){
  if (hMonitor := this.GetMonitorHandle(Display)){
   PHYSICAL_MONITOR := ""
   PhysicalMonitors := this.GetNumberOfPhysicalMonitorsFromHMONITOR(hMonitor)
   hPhysicalMonitor := this.GetPhysicalMonitorsFromHMONITOR(hMonitor, PhysicalMonitors, &PHYSICAL_MONITOR)
   if (SetMethodName = "SetMonitorVCPFeature" || SetMethodName = "SetMonitorColorTemperature"){
    Setting := this.%SetMethodName%(hPhysicalMonitor, Setting, params*)
    this.DestroyPhysicalMonitors(PhysicalMonitors, &PHYSICAL_MONITOR)
    return Setting
   }
   GetMethodName := RegExReplace(SetMethodName, "S(.*)", "G$1")
   GetSetting := this.%GetMethodName%(hPhysicalMonitor)
   Setting := (Setting < GetSetting["Minimum"]) ? GetSetting["Minimum"]
    : (Setting > GetSetting["Maximum"]) ? GetSetting["Maximum"]
    : (Setting)
   this.%SetMethodName%(hPhysicalMonitor, Setting)
   this.DestroyPhysicalMonitors(PhysicalMonitors, &PHYSICAL_MONITOR)
   return Setting
  }
  throw Error("Unable to get handle to monitor. Error: " Format("0x{:X}", A_LastError))
 }

 VoidSetting(VoidMethodName, Display := ""){
  if (hMonitor := this.GetMonitorHandle(Display)){
   PHYSICAL_MONITOR := ""
   PhysicalMonitors := this.GetNumberOfPhysicalMonitorsFromHMONITOR(hMonitor)
   hPhysicalMonitor := this.GetPhysicalMonitorsFromHMONITOR(hMonitor, PhysicalMonitors, &PHYSICAL_MONITOR)
   bool := this.%VoidMethodName%(hPhysicalMonitor)
   this.DestroyPhysicalMonitors(PhysicalMonitors, &PHYSICAL_MONITOR)
   return bool
  }
  throw Error("Unable to get handle to monitor. Error: " Format("0x{:X}", A_LastError))
 }

 GammaSetting(GammaMethodName, Red := "", Green := "", Blue := "", Display := ""){
  MonitorInfo := this.EnumDisplayMonitors()
  if (!Display){
   for i, Info in MonitorInfo {
    if (Info["Primary"]) {
     Display := i
     break
    }
   }
  } else if (!IsNumber(Display)){
   for i, Info in MonitorInfo {
    if (MonitorInfo[i]["Name"] = Display) {
     Display := i
     break
    }
   }
  }
  if (Display > MonitorInfo.Length){
   for i, Info in MonitorInfo {
    if (Info["Primary"]) {
     Display := i
     break
    }
   }
  }
  if (hDC := this.CreateDC(MonitorInfo[Display]["Name"])){
   if (GammaMethodName = "SetDeviceGammaRamp"){
    Red := (Red < 0) ? 0 : (Red > 100) ? 100 : Red
    Green := (Green < 0) ? 0 : (Green > 100) ? 100 : Green
    Blue := (Blue < 0) ? 0 : (Blue > 100) ? 100 : Blue
    r := Round((2.56 * Red) - 128, 1), g := Round((2.56 * Green) - 128, 1), b := Round((2.56 * Blue) - 128, 1)
    this.SetDeviceGammaRamp(hDC, r, g, b)
    this.DeleteDC(hDC)
    return Map("Red", Red, "Green", Green, "Blue", Blue)
   }
   GammaRamp := this.GetDeviceGammaRamp(hDC)
   for Color, GammaLevel in GammaRamp
    GammaRamp[Color] := Round((GammaLevel + 128) / 2.56, 1)
   this.DeleteDC(hDC)
   return GammaRamp
  }
  this.DeleteDC(hDC)
  throw Error("Unable to get Device Context. Error: " Format("0x{:X}", A_LastError))
 }

 ; ===== GET (DllCall) METHODS ===== ;

 GetMonitorBrightness(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorBrightness", "ptr", hMonitor, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorBrightness failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorContrast(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorContrast", "ptr", hMonitor, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorContrast failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetDeviceGammaRamp(hMonitor){
  if (DllCall("gdi32\GetDeviceGammaRamp", "ptr", hMonitor, "ptr", GAMMA_RAMP := Buffer(1536)))
   return Map("Red", NumGet(GAMMA_RAMP, 2, "ushort") - 128, "Green", NumGet(GAMMA_RAMP, 514, "ushort") - 128, "Blue", NumGet(GAMMA_RAMP, 1026, "ushort") - 128)
  throw Error("GetDeviceGammaRamp failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorRedDrive(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 0, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorRedDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorGreenDrive(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 1, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorGreenDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorBlueDrive(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 2, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorBlueDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorRedGain(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 0, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorRedGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorGreenGain(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 1, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorGreenGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorBlueGain(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 2, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorBlueGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorDisplayAreaWidth(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorDisplayAreaSize", "ptr", hMonitor, "ptr", 0, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorDisplayAreaWidth failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorDisplayAreaHeight(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorDisplayAreaSize", "ptr", hMonitor, "ptr", 1, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorDisplayAreaHeight failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorDisplayAreaPositionHorizontal(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorDisplayAreaPosition", "ptr", hMonitor, "ptr", 0, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorDisplayAreaPositionHorizontal failed. Error: " Format("0x{:X}", A_LastError))
 }
 GetMonitorDisplayAreaPositionVertical(hMonitor, Minimum := 0, Current := 0, Maximum := 0){
  if (DllCall("dxva2\GetMonitorDisplayAreaPosition", "ptr", hMonitor, "ptr", 1, "uint*", &Minimum, "uint*", &Current, "uint*", &Maximum))
   return Map("Minimum", Minimum, "Current", Current, "Maximum", Maximum)
  throw Error("GetMonitorDisplayAreaPositionVertical failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetVCPFeatureAndVCPFeatureReply(hMonitor, VCPCode, vct := 0, CurrentValue := 0, MaximumValue := 0){
  static VCP_CODE_TYPE := Map(0x00000000, "MC_MOMENTARY", 0x00000001, "MC_SET_PARAMETER")
  if (DllCall("dxva2\GetVCPFeatureAndVCPFeatureReply", "ptr", hMonitor, "ptr", VCPCode, "uint*", vct, "uint*", &CurrentValue, "uint*", &MaximumValue))
   return Map("VCPCode", Format("0x{:X}", VCPCode), "VCPCodeType", VCP_CODE_TYPE[vct], "Current", CurrentValue, "Maximum", MaximumValue ? MaximumValue : 0)
  throw Error("GetVCPFeatureAndVCPFeatureReply failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorCapabilitiesStringLength(hMonitor, CapabilitiesStrLen := 0){
  if (DllCall("dxva2\GetCapabilitiesStringLength", "ptr", hMonitor, "uint*", &CapabilitiesStrLen))
   return CapabilitiesStrLen
  throw Error("GetMonitorCapabilitiesStringLength failed. Error: " Format("0x{:X}", A_LastError))
 }

 MonitorCapabilitiesRequestAndCapabilitiesReply(hMonitor, ASCIICapabilitiesString := "", CapabilitiesStrLen := 0){
  if (CapabilitiesStrLen := this.GetMonitorCapabilitiesStringLength(hMonitor)){
   ASCIICapabilitiesString := Buffer(CapabilitiesStrLen)
   if (DllCall("dxva2\GetCapabilitiesStringLength", "ptr", hMonitor, "ptr", ASCIICapabilitiesString.Ptr, "uint", CapabilitiesStrLen))
    return ASCIICapabilitiesString
  }
  throw Error("MonitorCapabilitiesRequestAndCapabilitiesReply failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorCapabilities(hMonitor, MonitorCapabilities := 0, SupportedColorTemperatures := 0){
  if (DllCall("dxva2\GetMonitorCapabilities", "ptr", hMonitor, "uint*", &MonitorCapabilities, "uint*", &SupportedColorTemperatures))
   return Map("MonitorCapabilities", MonitorCapabilities, "SupportedColorTemperatures", SupportedColorTemperatures)
  throw Error("GetMonitorCapabilities failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorColorTemperature(hMonitor, CurrentColorTemperature := 0){
  if (DllCall("dxva2\GetMonitorColorTemperature", "ptr", hMonitor, "uint*", &CurrentColorTemperature))
   return CurrentColorTemperature
  throw Error("GetMonitorColorTemperature failed. Error: " Format("0x{:X}", A_LastError))
 }

 GetMonitorTechnologyType(hMonitor, DisplayTechnologyType := 0){
  if (DllCall("dxva2\GetMonitorTechnologyType", "ptr", hMonitor, "uint*", &DisplayTechnologyType))
   return DisplayTechnologyType
  throw Error("GetMonitorTechnologyType failed. Error: " Format("0x{:X}", A_LastError))
 }

 ; ===== SET (DllCall) METHODS ===== ;

 SetMonitorBrightness(hMonitor, Brightness){
  if (DllCall("dxva2\SetMonitorBrightness", "ptr", hMonitor, "uint", Brightness))
   return Brightness
  throw Error("SetMonitorBrightness failed. Error: " Format("0x{:X}", A_LastError))
 }

 SetMonitorContrast(hMonitor, Contrast){
  if (DllCall("dxva2\SetMonitorContrast", "ptr", hMonitor, "uint", Contrast))
   return Contrast
  throw Error("SetMonitorContrast failed. Error: " Format("0x{:X}", A_LastError))
 }

 SetDeviceGammaRamp(hMonitor, red, green, blue){
  GAMMA_RAMP := Buffer(1536)
  loop 256 {
   i := A_Index - 1
   NumPut("ushort", (r := (red + 128) * i) > 65535 ? 65535 : r, GAMMA_RAMP, 2 * i)
   NumPut("ushort", (g := (green + 128) * i) > 65535 ? 65535 : g, GAMMA_RAMP, 512 + 2 * i)
   NumPut("ushort", (b := (blue + 128) * i) > 65535 ? 65535 : b, GAMMA_RAMP, 1024 + 2 * i)
  }
  if (DllCall("gdi32\SetDeviceGammaRamp", "ptr", hMonitor, "ptr", GAMMA_RAMP))
   return true
  throw Error("SetDeviceGammaRamp failed. Error: " Format("0x{:X}", A_LastError))
 }

 SetMonitorRedDrive(hMonitor, RedDrive){ ; 0
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 0, "uint", RedDrive))
   return true
  throw Error("SetMonitorRedDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorGreenDrive(hMonitor, GreenDrive){ ; 1
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 1, "uint", GreenDrive))
   return true
  throw Error("SetMonitorGreenDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorBlueDrive(hMonitor, BlueDrive){ ; 2
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueDrive", "ptr", hMonitor, "ptr", 2, "uint", BlueDrive))
   return true
  throw Error("SetMonitorBlueDrive failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorRedGain(hMonitor, RedGain){
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 0, "uint", RedGain))
   return true
  throw Error("SetMonitorRedGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorGreenGain(hMonitor, GreenGain){
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 1, "uint", GreenGain))
   return true
  throw Error("SetMonitorGreenGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorBlueGain(hMonitor, BlueGain){
  if (DllCall("dxva2\SetMonitorRedGreenOrBlueGain", "ptr", hMonitor, "ptr", 2, "uint", BlueGain))
   return true
  throw Error("SetMonitorBlueGain failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorDisplayAreaWidth(hMonitor, DisplayAreaWidth){
  if (DllCall("dxva2\SetMonitorDisplayAreaSize", "ptr", hMonitor, "ptr", 0, "uint", DisplayAreaWidth))
   return true
  throw Error("SetMonitorDisplayAreaWidth failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorDisplayAreaHeight(hMonitor, DisplayAreaHeight){
  if (DllCall("dxva2\SetMonitorDisplayAreaSize", "ptr", hMonitor, "ptr", 1, "uint", DisplayAreaHeight))
   return true
  throw Error("SetMonitorDisplayAreaHeight failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorDisplayAreaPositionHorizontal(hMonitor, NewHorizontalPosition){
  if (DllCall("dxva2\SetMonitorDisplayAreaPosition", "ptr", hMonitor, "ptr", 0, "uint", NewHorizontalPosition))
   return true
  throw Error("SetMonitorDisplayAreaPositionHorizontal failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorDisplayAreaPositionVertical(hMonitor, NewVerticalPosition){
  if (DllCall("dxva2\SetMonitorDisplayAreaPosition", "ptr", hMonitor, "ptr", 1, "uint", NewVerticalPosition))
   return true
  throw Error("SetMonitorDisplayAreaPositionVertical failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorVCPFeature(hMonitor, VCPCode, NewValue){
  if (DllCall("dxva2\SetVCPFeature", "ptr", hMonitor, "ptr", VCPCode, "uint", NewValue))
   return Map("VCPCode", Format("0x{:X}", VCPCode), "NewValue", NewValue)
  throw Error("SetMonitorVCPFeature failed. Error: " Format("0x{:X}", A_LastError))
 }
 SetMonitorColorTemperature(hMonitor, CurrentColorTemperature){
  if (DllCall("dxva2\SetMonitorColorTemperature", "ptr", hMonitor, "uint", CurrentColorTemperature))
   return CurrentColorTemperature
  throw Error("SetMonitorColorTemperature failed. Error: " Format("0x{:X}", A_LastError))
 }

 DegaussMonitor(hMonitor){
  if (DllCall("dxva2\DegaussMonitor", "ptr", hMonitor))
   return true
  throw Error("DegaussMonitor failed. Error: " Format("0x{:X}", A_LastError))
 }
 RestoreMonitorFactoryDefaults(hMonitor){
  if (DllCall("dxva2\RestoreMonitorFactoryDefaults", "ptr", hMonitor))
   return true
  throw Error("RestoreMonitorFactoryDefaults failed. Error: " Format("0x{:X}", A_LastError))
 }
 RestoreMonitorFactoryColorDefaults(hMonitor){
  if (DllCall("dxva2\RestoreMonitorFactoryColorDefaults", "ptr", hMonitor))
   return true
  throw Error("RestoreMonitorFactoryColorDefaults failed. Error: " Format("0x{:X}", A_LastError))
 }
 SaveCurrentMonitorSettings(hMonitor){
  if (DllCall("dxva2\SaveCurrentMonitorSettings", "ptr", hMonitor))
   return true
  throw Error("SaveCurrentMonitorSettings failed. Error: " Format("0x{:X}", A_LastError))
 }
}

; Standalone callback for EnumDisplayMonitors (AHK v2)
MonitorEnumProc(hMonitor, hDC, pRECT, ObjectAddr){
 try {
  DisplayMonitors := ObjFromPtrAddRef(ObjectAddr)
  MonitorData := Monitor.GetMonitorInfo(hMonitor)
  DisplayMonitors.Push(MonitorData)
 } catch
  return false
 return true
}
