# -*- mode: python ; coding: utf-8 -*-
"""
PyInstaller spec file for spotDL desktop app.
Build with: pyinstaller spotdl-app.spec
"""

import sys
import os
from PyInstaller.utils.hooks import collect_submodules

block_cipher = None

# Collect all spotdl submodules (providers are loaded dynamically)
spotdl_imports = collect_submodules('spotdl')

hidden_imports = spotdl_imports + [
    # Uvicorn internals
    'uvicorn.logging',
    'uvicorn.loops',
    'uvicorn.loops.auto',
    'uvicorn.protocols',
    'uvicorn.protocols.http',
    'uvicorn.protocols.http.auto',
    'uvicorn.protocols.http.h11_impl',
    'uvicorn.protocols.websockets',
    'uvicorn.protocols.websockets.auto',
    'uvicorn.protocols.websockets.websockets_impl',
    'uvicorn.lifespan',
    'uvicorn.lifespan.on',
    # FastAPI
    'fastapi',
    'fastapi.openapi',
    'fastapi.openapi.utils',
    'starlette.responses',
    'starlette.staticfiles',
    'starlette.websockets',
    # Audio/video
    'yt_dlp',
    'pytube',
    'pytube.innertube',
    'ytmusicapi',
    # Other deps
    'pykakasi',
    'pykakasi.properties',
    'text_unidecode',
    'rapidfuzz',
    'mutagen',
    'spotipy',
    'soundcloud_v2',
    'syncedlyrics',
    'websockets',
    'h11',
    'anyio',
    'anyio._backends',
    'anyio._backends._asyncio',
    'curl_cffi',
]

# Locate package data directories
import importlib
def pkg_data(pkg_name, subdir=''):
    """Get (src, dest) tuple for package data files."""
    mod = importlib.import_module(pkg_name)
    pkg_dir = os.path.dirname(mod.__file__)
    src = os.path.join(pkg_dir, subdir) if subdir else pkg_dir
    dest = os.path.join(pkg_name.replace('.', os.sep), subdir) if subdir else pkg_name.replace('.', os.sep)
    return (src, dest)

# Data files: custom web UI + package data that PyInstaller misses
datas = [
    ('web-ui/index.html', 'web-ui'),
    ('web-ui/favicon.ico', 'web-ui'),
    pkg_data('pykakasi', 'data'),       # Japanese transliteration dictionaries
    pkg_data('certifi'),                 # CA certificates
    pkg_data('ytmusicapi', 'locales'),   # ytmusicapi translation files
]

a = Analysis(
    ['app.py'],
    pathex=[],
    binaries=[],
    datas=datas,
    hiddenimports=hidden_imports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[
        'tkinter', '_tkinter',
        'matplotlib', 'numpy', 'scipy', 'pandas',
        'PIL', 'cv2', 'torch', 'tensorflow',
    ],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

if sys.platform == 'darwin':
    # macOS: Create .app bundle
    exe = EXE(
        pyz,
        a.scripts,
        [],
        exclude_binaries=True,
        name='spotDL',
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
    )
    coll = COLLECT(
        exe,
        a.binaries,
        a.zipfiles,
        a.datas,
        strip=False,
        upx=False,
        name='spotDL',
    )
    app = BUNDLE(
        coll,
        name='spotDL.app',
        bundle_identifier='com.spotdl.app',
        info_plist={
            'CFBundleName': 'spotDL',
            'CFBundleDisplayName': 'spotDL',
            'CFBundleVersion': '1.0.0',
            'CFBundleShortVersionString': '1.0.0',
            'NSHighResolutionCapable': True,
        },
    )
else:
    # Windows: Create single .exe
    exe = EXE(
        pyz,
        a.scripts,
        a.binaries,
        a.zipfiles,
        a.datas,
        [],
        name='spotDL',
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        icon=None,
    )
