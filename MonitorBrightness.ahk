; =================================================================================================== ;
; 모니터 밝기 제어 (DDC/CI) - AutoHotkey v2.0
; Dell 등 DDC/CI 지원 모니터의 실제 백라이트 밝기를 핫키로 조절합니다.
; HDR 모드에서는 SDR 콘텐츠 밝기(DisplayConfig API) → 실패 시 감마 램프로 폴백합니다.
; =================================================================================================== ;

#Requires AutoHotkey v2.0

#Include "Monitor.ahk"
#Include "SdrWhiteLevel.ahk"

; ----- 설정 (필요 시 수정) -----
BRIGHTNESS_STEP   := 10      ; 한 번에 증감할 밝기 단계 (0~100 범위, DDC/CI용)
RESET_LEVEL       := 50      ; 리셋 시 설정할 밝기 (0~100)
RESET_SDR_NITS    := 240     ; HDR 시 SDR 밝기 리셋 값 (nits)
GAMMA_MIN         := 20      ; 감마 폴백 최소 %
GAMMA_MAX         := 100     ; 감마 폴백 최대 %
TOOLTIP_TIMEOUT   := 1200    ; 툴팁 표시 시간(ms)

; ----- 로깅 -----
LOG_ENABLED       := true    ; true = 로그 기록, false = 끄기
LOG_PATH          := A_ScriptDir "\monitor_brightness.log"   ; 프로젝트(스크립트) 디렉토리

; ----- 인스턴스 / 폴백용 -----
mon := Monitor()
GammaFallbackLevel := 100

; 로그 한 줄 기록 (LOG_ENABLED일 때만, 타임스탬프 자동)
Log(msg) {
 global LOG_ENABLED, LOG_PATH
 if (!LOG_ENABLED || !LOG_PATH)
  return
 try {
  ts := FormatTime(, "yyyy-MM-dd HH:mm:ss")
  FileAppend "[" ts "] " msg "`n", LOG_PATH, "UTF-8"
 } catch
  {}  ; 로그 실패 시 무시
}

Log("MonitorBrightness started")

; ----- 밝기 증감: HDR이면 SDR 먼저 → DDC/CI → 감마 -----
AdjustBrightness(delta) {
 global mon, BRIGHTNESS_STEP, TOOLTIP_TIMEOUT, GammaFallbackLevel, GAMMA_MIN, GAMMA_MAX
 global SDR_NITS_STEP
 try {
  infos := mon.GetInfo()
  if (!infos || !infos.Length)
   return ShowTooltip("모니터 정보를 가져올 수 없습니다.")

  ; 1) HDR 시 SDR 콘텐츠 밝기 먼저 시도 (지원되면 사용)
  deltaNits := (delta > 0) ? SDR_NITS_STEP : -SDR_NITS_STEP
  sdrResult := AdjustSdrWhiteLevel(deltaNits)
  sdrCount := sdrResult[1]
  sdrNits  := sdrResult[2]
  if (sdrCount > 0) {
   Log("Adjust SDR count=" sdrCount " nits=" Round(sdrNits))
   ShowTooltip("밝기(SDR): " Round(sdrNits) " nits`n(HDR SDR 콘텐츠 밝기)", TOOLTIP_TIMEOUT)
   return
  }

  ; 2) SDR 미지원/실패 → DDC/CI 하드웨어 밝기
  updated := 0
  lastPct := 0
  for i, info in infos {
   try {
    b := mon.GetBrightness(i)
    minV := b["Minimum"]
    maxV := b["Maximum"]
    cur  := b["Current"]
    newV := cur + delta
    newV := (newV < minV) ? minV : (newV > maxV) ? maxV : newV
    mon.SetBrightness(newV, i)
    updated++
    span := maxV - minV
    lastPct := span ? Round(100 * (newV - minV) / span) : 0
   } catch
    continue
  }

  if (updated > 0) {
   Log("Adjust DDC/CI count=" updated " pct=" lastPct)
   ShowTooltip("밝기: " lastPct " %", TOOLTIP_TIMEOUT)
   return
  }

  ; 3) DDC/CI도 실패 → 감마 램프 폴백
  if (LOG_ENABLED)
   Log("SDR 진단: " DiagnoseSdrSupport())
  GammaFallbackLevel := GammaFallbackLevel + delta
  if (GammaFallbackLevel < GAMMA_MIN)
   GammaFallbackLevel := GAMMA_MIN
  if (GammaFallbackLevel > GAMMA_MAX)
   GammaFallbackLevel := GAMMA_MAX
  try {
   mon.SetGammaRamp(GammaFallbackLevel, GammaFallbackLevel, GammaFallbackLevel)
   Log("Adjust Gamma level=" GammaFallbackLevel)
   ShowTooltip("밝기(감마): " GammaFallbackLevel " %`n(화면만 조절)", TOOLTIP_TIMEOUT)
  } catch as e {
   Log("Gamma failed: " e.Message)
   ShowTooltip("감마 적용 실패: " e.Message)
  }
 } catch as err {
  Log("Adjust error: " err.Message)
  ShowTooltip("오류: " err.Message)
 }
}

; ----- 밝기 리셋 (SDR 먼저 → DDC/CI → 감마) -----
ResetBrightness() {
 global mon, RESET_LEVEL, RESET_SDR_NITS, TOOLTIP_TIMEOUT, GammaFallbackLevel, GAMMA_MAX
 try {
  GammaFallbackLevel := GAMMA_MAX
  try
   mon.SetGammaRamp(100, 100, 100)
  catch
   {}

  ; SDR 먼저 (HDR일 때)
  sdrCount := SetSdrWhiteLevelAll(RESET_SDR_NITS)
  if (sdrCount > 0) {
   Log("Reset SDR count=" sdrCount " nits=" RESET_SDR_NITS)
   ShowTooltip("밝기(SDR) 리셋: " RESET_SDR_NITS " nits", TOOLTIP_TIMEOUT)
   return
  }

  infos := mon.GetInfo()
  if (infos && infos.Length) {
   updated := 0
   for i, info in infos {
    try {
     mon.SetBrightness(RESET_LEVEL, i)
     updated++
    } catch
     continue
   }
   if (updated > 0) {
    Log("Reset DDC/CI count=" updated " level=" RESET_LEVEL)
    ShowTooltip("밝기 리셋: " RESET_LEVEL " %", TOOLTIP_TIMEOUT)
    return
   }
  }

  Log("Reset Gamma 100%")
  ShowTooltip("밝기(감마) 리셋: 100 %", TOOLTIP_TIMEOUT)
 } catch as err {
  Log("Reset error: " err.Message)
  ShowTooltip("오류: " err.Message)
 }
}

; ----- 현재 밝기 표시 (DDC/CI 또는 SDR) -----
ShowCurrentBrightness() {
 global mon, TOOLTIP_TIMEOUT, SDR_NITS_MIN, SDR_NITS_MAX
 try {
  b := mon.GetBrightness()
  minV := b["Minimum"]
  maxV := b["Maximum"]
  cur  := b["Current"]
  span := maxV - minV
  pct  := span ? Round(100 * (cur - minV) / span) : 0
  ShowTooltip("밝기: " cur " (" pct "%)", TOOLTIP_TIMEOUT)
  return
 } catch
  {}
 try {
  targets := GetDisplayConfigTargets()
  for t in targets {
   r := GetSdrWhiteLevel(t.low, t.high, t.id)
   if (r[1]) {
    nits := r[2]
    pct := Round(100 * (nits - SDR_NITS_MIN) / (SDR_NITS_MAX - SDR_NITS_MIN))
    ShowTooltip("밝기(SDR): " Round(nits) " nits (" pct "%)", TOOLTIP_TIMEOUT)
    return
   }
  }
 } catch
  {}
 ShowTooltip("밝기 조회 실패", TOOLTIP_TIMEOUT)
}

ShowTooltip(text, timeout := 1500) {
 ToolTip(text)
 SetTimer () => ToolTip(), -timeout
}

; ===== 핫키 =====
; Ctrl+Alt+Up   : 밝기 증가
; Ctrl+Alt+Down : 밝기 감소
; Ctrl+Alt+0    : 밝기 리셋 (50%)
; Ctrl+Alt+.    : 현재 밝기 표시

^!Up::    AdjustBrightness(BRIGHTNESS_STEP)
^!Down::  AdjustBrightness(-BRIGHTNESS_STEP)

^!Numpad0:: ResetBrightness()
^!0::      ResetBrightness()

^!NumpadDot:: ShowCurrentBrightness()
^!.::        ShowCurrentBrightness()
