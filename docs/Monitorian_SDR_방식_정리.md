# Monitorian의 SDR 콘텐츠 밝기 조절 방식 정리

GitHub [emoacht/Monitorian](https://github.com/emoacht/Monitorian) v4.13에서 추가된 **SDR content brightness**(HDR 사용 시 SDR 콘텐츠 밝기) 조절이 어떻게 구현되어 있는지 정리한 문서입니다.

---

## 1. 사용하는 API

Monitorian은 **Windows Display Config API**를 사용합니다.

| 용도 | API | 비고 |
|------|-----|------|
| 디스플레이 경로 열거 | `GetDisplayConfigBufferSizes`, `QueryDisplayConfig` | User32.dll |
| SDR 화이트 레벨 **읽기** | `DisplayConfigGetDeviceInfo` + `DISPLAYCONFIG_DEVICE_INFO_GET_SDR_WHITE_LEVEL` (11) | 공식 문서 있음 |
| SDR 화이트 레벨 **쓰기** | `DisplayConfigSetDeviceInfo` + **`DISPLAYCONFIG_DEVICE_INFO_SET_SDR_WHITE_LEVEL = 0xFFFFFFEE`** | **비공개(Undocumented)** |

쓰기용 타입 `0xFFFFFFEE`는 Windows SDK에 공개되어 있지 않고, Monitorian이 역공학으로 사용하는 값입니다.

---

## 2. 값의 의미 (SDR White Level)

- **단위**: API에는 "80 nits × 1000" 단위로 전달합니다.
  - 예: **1000** → 80 nits  
  - 예: **2000** → 160 nits  
  - 공식: `nits = (SDRWhiteLevel / 1000.0) * 80`
- **역변환**: `SDRWhiteLevel = (uint)Round((nits / 80.0) * 1000)`

Windows 설정의 "SDR 콘텐츠 밝기" 슬라이더와 동일한 값을 제어하는 것으로 보입니다.

---

## 3. 구현 흐름 (Monitorian)

1. **디스플레이 경로 열거**
   - `GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, ...)` 로 경로/모드 개수 조회
   - `QueryDisplayConfig(...)` 로 `DISPLAYCONFIG_PATH_INFO[]`, `DISPLAYCONFIG_MODE_INFO[]` 획득
   - 각 경로의 **target**에 해당하는 모드에서 `adapterId`(LUID), `id` 추출

2. **모니터별 식별자**
   - 위에서 얻은 `(adapterId, id)` 쌍을 **DisplayIdSet** / **Luid** 로 보관  
   - 이게 `DisplayConfigGetDeviceInfo` / `DisplayConfigSetDeviceInfo`에 넘기는 디스플레이 식별자입니다.

3. **SDR 화이트 레벨 읽기**
   - `DISPLAYCONFIG_SDR_WHITE_LEVEL` 구조체 준비:
     - `header.type` = `DISPLAYCONFIG_DEVICE_INFO_GET_SDR_WHITE_LEVEL` (11)
     - `header.size` = 구조체 크기
     - `header.adapterId` = LUID, `header.id` = id
   - `DisplayConfigGetDeviceInfo(ref whiteLevel)` 호출
   - 반환된 `SDRWhiteLevel`을 `(SDRWhiteLevel / 1000F * 80F)` 로 nits 변환

4. **SDR 화이트 레벨 쓰기**
   - **비공개** 구조체 `DISPLAYCONFIG_SET_SDR_WHITE_LEVEL` 사용:
     ```c
     struct DISPLAYCONFIG_SET_SDR_WHITE_LEVEL {
         DISPLAYCONFIG_DEVICE_INFO_HEADER header;  // type = 0xFFFFFFEE, size, adapterId, id
         uint SDRWhiteLevel;   // (nits/80)*1000 로 계산한 값
         byte flag;            // 1 로 설정
     };
     ```
   - `DisplayConfigSetDeviceInfo(ref whiteLevel.header)` 호출  
     (C#에서는 구조체 전체를 ref로 넘기면 헤더 주소부터 전달됨)

5. **HDR 여부 판별**
   - SDR 밝기 조절은 **HDR가 켜진 모니터**에만 의미 있음
   - Monitorian은 `DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2`(타입 15)로 `activeColorMode == HDR` 인지 확인한 뒤, HDR인 모니터만 `HdrMonitorItem`으로 SDR white level을 제어합니다.

---

## 4. 핵심 구조체 (C/C# 기준, AHK DllCall 참고)

- **DISPLAYCONFIG_DEVICE_INFO_HEADER**  
  `type`(uint32) + `size`(uint32) + `adapterId`(LUID 8바이트) + `id`(uint32) → **20바이트**
- **LUID**  
  `LowPart`(uint32) + `HighPart`(int32) → **8바이트**
- **DISPLAYCONFIG_SET_SDR_WHITE_LEVEL**  
  header(20) + `SDRWhiteLevel`(uint32) + `flag`(byte) → **25바이트** (정렬에 따라 28바이트까지 고려)

---

## 5. AHK에서 동일하게 하려면

1. **User32.dll**  
   - `GetDisplayConfigBufferSizes`  
   - `QueryDisplayConfig`  
   - `DisplayConfigGetDeviceInfo`  
   - `DisplayConfigSetDeviceInfo`  
   를 DllCall로 호출해야 합니다.

2. **QueryDisplayConfig**  
   - 출력으로 받는 `DISPLAYCONFIG_PATH_INFO`, `DISPLAYCONFIG_MODE_INFO` 배열을 AHK `Buffer()`로 잡고, 각 target에 대한 `adapterId`(LUID), `id`를 파싱해야 합니다.

3. **디스플레이 선택**  
   - 보통은 “주 모니터” 또는 “현재 포커스 모니터”에 해당하는 path의 target `(adapterId, id)`만 사용합니다.

4. **비공개 API**  
   - `0xFFFFFFEE`와 `DISPLAYCONFIG_SET_SDR_WHITE_LEVEL` 구조체는 비공개이므로, Windows 버전/빌드에 따라 동작이 바뀌거나 제거될 수 있습니다. Monitorian과 동일한 방식이지만, 사용 책임은 스크립트 작성자에게 있습니다.

---

## 6. 참고 커밋 / 파일

- **SDR white level 제어 추가**:  
  [Add functionality to control SDR white level under HDR](https://github.com/emoacht/Monitorian/commit/a2d14795f24e585af70a84cfdb2b981bcf895b63)  
  [Enable to control SDR white level](https://github.com/emoacht/Monitorian/commit/63a8a4f9914967d993032c41b4fdc8f49ca5e0a7)
- **소스 파일**  
  - `Source/Monitorian.Core/Models/Monitor/DisplayConfig.cs`  
    - `GetSdrWhiteLevel`, `SetSdrWhiteLevel`, `DISPLAYCONFIG_SET_SDR_WHITE_LEVEL`, 타입 `0xFFFFFFEE` 정의  
  - `Source/Monitorian.Core/Models/Monitor/HdrMonitorItem.cs`  
    - HDR 모니터에 대해 SDR white level 읽기/쓰기 호출

---

## 7. 요약

| 항목 | 내용 |
|------|------|
| **읽기** | 공식 API `DisplayConfigGetDeviceInfo` + 타입 11 (GET_SDR_WHITE_LEVEL) |
| **쓰기** | 비공개 타입 **0xFFFFFFEE** (SET_SDR_WHITE_LEVEL) + `DisplayConfigSetDeviceInfo` |
| **값** | 80 nits × (SDRWhiteLevel/1000), 슬라이더와 동일한 SDR 콘텐츠 밝기 |
| **조건** | HDR 활성화된 모니터에만 의미 있음, Windows 11 (22621+) 등에서 사용 |

이 방식을 AHK v2에서 DllCall + Buffer로 구현하면, 현재 사용 중인 DDC/CI 밝기 스크립트에 “HDR일 때만 SDR white level 제어”를 붙이는 형태로 확장할 수 있습니다.
