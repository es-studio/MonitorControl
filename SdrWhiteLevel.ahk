; =================================================================================================== ;
; SDR White Level (HDR 시 SDR 콘텐츠 밝기) - DisplayConfig 비공개 API
; Monitorian 방식: DisplayConfigSetDeviceInfo + type 0xFFFFFFEE
; =================================================================================================== ;

; DISPLAYCONFIG_DEVICE_INFO_GET_SDR_WHITE_LEVEL = 11
; DISPLAYCONFIG_DEVICE_INFO_SET_SDR_WHITE_LEVEL = 0xFFFFFFEE (Undocumented)
; nits = (SDRWhiteLevel/1000)*80  ↔  SDRWhiteLevel = Round((nits/80)*1000)

global SDR_NITS_MIN := 80
global SDR_NITS_MAX := 480
global SDR_NITS_STEP := 24   ; 한 번에 ±24 nits (대략 5% 구간)

; 활성 디스플레이 경로에서 (adapterId.LowPart, HighPart, targetId) 목록 반환
GetDisplayConfigTargets() {
 static QDC_ONLY_ACTIVE_PATHS := 2
 numPath := 0
 numMode := 0
 if (DllCall("User32\GetDisplayConfigBufferSizes", "uint", QDC_ONLY_ACTIVE_PATHS, "uint*", &numPath, "uint*", &numMode) != 0)
  return []
 pathSize := 72   ; DISPLAYCONFIG_PATH_INFO
 pathBuf := Buffer(pathSize * numPath)
 modeBuf := Buffer(64 * numMode)  ; DISPLAYCONFIG_MODE_INFO
 if (DllCall("User32\QueryDisplayConfig", "uint", QDC_ONLY_ACTIVE_PATHS, "uint*", &numPath, "ptr", pathBuf, "uint*", &numMode, "ptr", modeBuf, "ptr", 0) != 0)
  return []
 targets := []
 loop numPath {
  i := A_Index - 1
  ; targetInfo starts at offset 20 in PATH_INFO; adapterId at 20 (8 bytes), id at 28 (4 bytes)
  o := 20 + i * pathSize
  low  := NumGet(pathBuf, o, "uint")
  high := NumGet(pathBuf, o + 4, "int")
  id   := NumGet(pathBuf, o + 8, "uint")
  targets.Push({ low: low, high: high, id: id })
 }
 return targets
}

; SDR 화이트 레벨 읽기 (nits). 반환: [성공여부, nits]
GetSdrWhiteLevel(low, high, id) {
 ; DISPLAYCONFIG_SDR_WHITE_LEVEL: header(20) + SDRWhiteLevel(4) = 24
 static GET_TYPE := 11
 buf := Buffer(24)
 NumPut("uint", GET_TYPE, buf, 0)
 NumPut("uint", 24, buf, 4)
 NumPut("uint", low, buf, 8)
 NumPut("int", high, buf, 12)
 NumPut("uint", id, buf, 16)
 if (DllCall("User32\DisplayConfigGetDeviceInfo", "ptr", buf) != 0)
  return [false, 0]
 raw := NumGet(buf, 20, "uint")
 nits := (raw / 1000.0) * 80.0
 return [true, nits]
}

; SDR 화이트 레벨 쓰기 (nits). 반환: [성공여부, 실패 시 LastError]
SetSdrWhiteLevel(low, high, id, nits) {
 ; DISPLAYCONFIG_SET_SDR_WHITE_LEVEL: header(20) + SDRWhiteLevel(4) + flag(1) = 25, 패딩 28
 static SET_TYPE := 0xFFFFFFEE
 buf := Buffer(28)
 NumPut("uint", SET_TYPE, buf, 0)
 NumPut("uint", 28, buf, 4)
 NumPut("uint", low, buf, 8)
 NumPut("int", high, buf, 12)
 NumPut("uint", id, buf, 16)
 raw := Round((nits / 80.0) * 1000.0)
 if (raw < 1000)
  raw := 1000
 if (raw > 6000)
  raw := 6000
 NumPut("uint", raw, buf, 20)
 NumPut("uchar", 1, buf, 24)
 ok := (DllCall("User32\DisplayConfigSetDeviceInfo", "ptr", buf) != 0) ? false : true
 if (!ok)
  return [false, DllCall("kernel32\GetLastError", "uint")]
 return [true, 0]
}

; 모든 지원 타겟에 대해 SDR nits 증감 적용. 반환: [적용개수, 마지막_nits]
AdjustSdrWhiteLevel(deltaNits) {
 targets := GetDisplayConfigTargets()
 if (!targets.Length)
  return [0, 0]
 updated := 0
 lastNits := 0
 for t in targets {
  try {
   result := GetSdrWhiteLevel(t.low, t.high, t.id)
   ok := result[1]
   nits := result[2]
  } catch
   continue
  if (!ok)
   continue
  newNits := nits + deltaNits
  if (newNits < SDR_NITS_MIN)
   newNits := SDR_NITS_MIN
  if (newNits > SDR_NITS_MAX)
   newNits := SDR_NITS_MAX
  setResult := SetSdrWhiteLevel(t.low, t.high, t.id, newNits)
  if (setResult[1])
   updated++, lastNits := newNits
 }
 return [updated, lastNits]
}

; SDR white level 지원 여부 (한 개라도 읽기 성공하면 true)
IsSdrWhiteLevelSupported() {
 targets := GetDisplayConfigTargets()
 for t in targets {
  try {
   if (GetSdrWhiteLevel(t.low, t.high, t.id)[1])
    return true
  } catch
   continue
 }
 return false
}

; 진단: SDR 미동작 시 로그용 문자열 반환 (타겟 수, Get 결과, Set 시도 시 LastError)
DiagnoseSdrSupport() {
 targets := GetDisplayConfigTargets()
 n := targets.Length
 if (n = 0)
  return "targets=0(QueryDisplayConfig 실패 또는 경로 없음)"
  msg := "targets=" n
 for t in targets {
  r := GetSdrWhiteLevel(t.low, t.high, t.id)
  msg .= " get=" (r[1] ? "ok(" Round(r[2]) "nits)" : "fail")
  if (r[1]) {
   setR := SetSdrWhiteLevel(t.low, t.high, t.id, r[2])
   msg .= " set=" (setR[1] ? "ok" : "fail")
   if (!setR[1])
    msg .= " err=" setR[2] " (50=미지원 87=잘못된매개변수)"
  }
  break  ; 첫 번째 타겟만 상세
 }
 return msg
}

; 모든 타겟에 SDR nits 고정값 설정 (리셋용). 적용 개수 반환
SetSdrWhiteLevelAll(nits) {
 if (nits < SDR_NITS_MIN)
  nits := SDR_NITS_MIN
 if (nits > SDR_NITS_MAX)
  nits := SDR_NITS_MAX
 targets := GetDisplayConfigTargets()
 count := 0
 for t in targets {
  try {
   if (!GetSdrWhiteLevel(t.low, t.high, t.id)[1])
    continue
   if (SetSdrWhiteLevel(t.low, t.high, t.id, nits)[1])
    count++
  } catch
   continue
 }
 return count
}
