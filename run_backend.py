import uvicorn
import os
os.chdir('F:/NEXUS-AI/backend')
uvicorn.run('main:app', host='127.0.0.1', port=8001)