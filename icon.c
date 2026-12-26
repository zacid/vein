/* Gives the window a red drop as its icon on Windows. Other systems take the icon from their app
   package. Blood has no call for this yet. */
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>

/* Whether a point is in the drop. x and y go from 0 to 1. */
static int in_drop(float x, float y) {
    float dx = x - 0.5f, dy = y - 0.64f, r = 0.32f;
    if (dx * dx + dy * dy <= r * r) return 1;
    if (y < 0.03f || y > 0.5f) return 0;
    /* The tip: it gets wider downwards until it meets the circle. */
    float t = (y - 0.03f) / 0.47f;
    float half = 0.288f * t * (0.62f + 0.38f * t);
    return dx >= -half && dx <= half;
}

static int in_shine(float x, float y) {
    float dx = x - 0.39f, dy = y - 0.68f;
    return dx * dx + dy * dy <= 0.0049f;
}

static HICON make_icon(int n) {
    static DWORD px[64 * 64];
    static BYTE mask[64 * 64 / 8];
    int x, y, i, j;
    if (n > 64) n = 64;
    for (y = 0; y < n; y++) {
        for (x = 0; x < n; x++) {
            /* 16 samples for each pixel give smooth edges. */
            int hit = 0, shine = 0;
            for (j = 0; j < 4; j++) {
                for (i = 0; i < 4; i++) {
                    float u = (x + (i + 0.5f) / 4) / n, v = (y + (j + 0.5f) / 4) / n;
                    hit += in_drop(u, v);
                    shine += in_shine(u, v);
                }
            }
            DWORD a = (DWORD)(hit * 255 / 16);
            DWORD red = 220 + (DWORD)(shine * 35 / 16), rest = 38 + (DWORD)(shine * 130 / 16);
            px[y * n + x] = a << 24 | red << 16 | rest << 8 | rest;
        }
    }
    ICONINFO info;
    info.fIcon = TRUE;
    info.xHotspot = 0;
    info.yHotspot = 0;
    info.hbmColor = CreateBitmap(n, n, 1, 32, px);
    info.hbmMask = CreateBitmap(n, n, 1, 1, mask);
    HICON icon = CreateIconIndirect(&info);
    DeleteObject(info.hbmColor);
    DeleteObject(info.hbmMask);
    return icon;
}

/* Returns 1 when this program has a window and its icon is set. */
int vein_set_icon(void) {
    HWND w = NULL;
    while ((w = FindWindowExW(NULL, w, NULL, L"Vein")) != NULL) {
        DWORD owner = 0;
        GetWindowThreadProcessId(w, &owner);
        if (owner != GetCurrentProcessId()) continue;
        SendMessageW(w, WM_SETICON, ICON_SMALL, (LPARAM)make_icon(GetSystemMetrics(SM_CXSMICON) * 2));
        SendMessageW(w, WM_SETICON, ICON_BIG, (LPARAM)make_icon(64));
        return 1;
    }
    return 0;
}
#else
int vein_set_icon(void) { return 1; }
#endif
