# -*- coding: utf-8 -*-
"""生成 Release APK 下载二维码。

用法（在工程根目录执行）：
    pip install "qrcode[pil]"
    python tool/make_qr.py "https://github.com/<你的GitHub用户名>/note_wall/releases/download/v1.0.0/NoteWall-v1.0.0.apk"

输出：docs/download-qr.png（README 里已引用该路径）
"""
import sys
from pathlib import Path

import qrcode
from qrcode.constants import ERROR_CORRECT_M


def main() -> None:
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    url = sys.argv[1].strip()
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parent.parent / "docs" / "download-qr.png"
    out.parent.mkdir(parents=True, exist_ok=True)

    qr = qrcode.QRCode(version=None, error_correction=ERROR_CORRECT_M, box_size=12, border=3)
    qr.add_data(url)
    qr.make(fit=True)
    img = qr.make_image(fill_color="#111827", back_color="white")
    img.save(out)
    print("二维码已生成：", out)
    print("内容：", url)


if __name__ == "__main__":
    main()
