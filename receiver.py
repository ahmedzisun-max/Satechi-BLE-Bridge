import asyncio, ctypes, sys
from bleak import BleakScanner, BleakClient
SERVICE = 'c01a0001-9d44-4c89-ab12-123456789abc'
CHAR = 'c01a0002-9d44-4c89-ab12-123456789abc'
def receive(sender, data):
    if len(data)!=1 or data[0] not in (1,2,3): return
    key={1:0x27,2:0x25,3:0x42}[data[0]]
    print('Received',data[0],flush=True)
    if '--test' not in sys.argv:
        flags=1 if key in (0x27,0x25) else 0
        ctypes.windll.user32.keybd_event(key,0,flags,0)
        ctypes.windll.user32.keybd_event(key,0,flags|2,0)
async def main():
    while True:
        try:
            print('Scanning for iPhone bridge...',flush=True)
            device=await BleakScanner.find_device_by_filter(lambda d,a: SERVICE in [s.lower() for s in a.service_uuids],timeout=15)
            if device:
                async with BleakClient(device) as client:
                    await client.start_notify(CHAR,receive)
                    print('Connected. Ready.',flush=True)
                    while client.is_connected: await asyncio.sleep(1)
        except Exception as e: print(type(e).__name__,str(e),flush=True)
        await asyncio.sleep(2)
if __name__=='__main__': asyncio.run(main())
