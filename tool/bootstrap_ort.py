"""Official Microsoft 1.20.0 NuGet iOS framework; TLS + pinned SHA-256."""
from pathlib import Path
import hashlib,io,json,os,urllib.request,zipfile
ROOT=Path(__file__).resolve().parents[1]
DEST=ROOT/'Dependencies/OnCareORT'
URL='https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.20.0/microsoft.ml.onnxruntime.1.20.0.nupkg'
PACKAGE_SHA='36dbafacb1bc532e92d02371bd70582a61105872561fc9982314854d1c7ebf72'
FRAMEWORK_SHA='d92cacf2ec95cddff5b4b87695b7772563cba0de6cfa28c81627ed2a8f9c399c'
def install(data):
    assert hashlib.sha256(data).hexdigest()==PACKAGE_SHA,'Official package hash mismatch'
    with zipfile.ZipFile(io.BytesIO(data)) as package:
        binary=package.read('runtimes/ios/native/onnxruntime.xcframework.zip')
        assert hashlib.sha256(binary).hexdigest()==FRAMEWORK_SHA,'Framework hash mismatch'
        for name in ('LICENSE','ThirdPartyNotices.txt'):(DEST/name).write_bytes(package.read(name))
    with zipfile.ZipFile(io.BytesIO(binary)) as framework:
        for name in framework.namelist():
            target=(DEST/name).resolve()
            assert target.is_relative_to(DEST.resolve()) and name.startswith('onnxruntime.xcframework/'),'Unsafe archive path'
        extraction_path=('\\\\?\\'+str(DEST.resolve())) if os.name=='nt' else str(DEST)
        framework.extractall(extraction_path)
    print(json.dumps({'onnxruntime':'1.20.0','official_package_sha256':PACKAGE_SHA,'framework_sha256':FRAMEWORK_SHA,'tls_verification':True}))
if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser();parser.add_argument('--package',type=Path);args=parser.parse_args()
    DEST.mkdir(parents=True,exist_ok=True)
    if args.package: data=args.package.read_bytes()
    else:
        with urllib.request.urlopen(URL,timeout=120) as response:data=response.read(300*1024*1024+1)
        assert len(data)<=300*1024*1024,'Package too large'
    install(data)
