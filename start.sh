#!/bin/bash
set -e

# 基础配置文件
cat > package.json <<'EOF'
{
  "name": "perler-bean-maker",
  "private": true,
  "version": "0.1.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "pdf-lib": "^1.17.1",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.3.0",
    "vite": "^5.0.0"
  }
}
EOF

cat > vite.config.ts <<'EOF'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
export default defineConfig({
  base: './',
  plugins: [react()],
  worker: {
    format: 'es'
  }
})
EOF

cat > tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src"],
  "references": [{ "path": "./tsconfig.node.json" }]
}
EOF

cat > tsconfig.node.json <<'EOF'
{
  "compilerOptions": {
    "composite": true,
    "skipLibCheck": true,
    "module": "ESNext",
    "moduleResolution": "bundler",
    "allowSyntheticDefaultImports": true
  },
  "include": ["vite.config.ts"]
}
EOF

cat > index.html <<'EOF'
<!DOCTYPE html>
<html lang="zh-CN">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml" href="/favicon.ico" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>拼豆图纸生成器</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
EOF

mkdir -p src/utils src/components src/palettes src/worker public

# src/types.ts
cat > src/types.ts <<'EOF'
export interface PaletteColor {
  code: string
  name: string
  hex: string
  rgb: [number, number, number]
}

export type PaletteBrand = 'MARD' | 'COCO' | '漫漫' | '盼盼' | '咪小窝' | 'Perler' | 'Hama' | 'Artkal'

export interface Config {
  brand: PaletteBrand
  gridW: number
  gridH: number
  maxColorCount: number | null
  denoiseEnable: boolean
  denoiseThreshold: number
  removeBg: boolean
  showGrid: boolean
  showCode: boolean
}

export interface Cell {
  x: number
  y: number
  color: PaletteColor | null
}

export type Grid = Cell[][]
EOF

# src/main.tsx
cat > src/main.tsx <<'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
)
EOF

# src/App.tsx
cat > src/App.tsx <<'EOF'
import React, { useState, useRef } from 'react'
import { Config, PaletteBrand, Grid, PaletteColor } from './types'
import ConfigPanel from './components/ConfigPanel'
import { PreviewCanvas } from './components/PreviewCanvas'
import BeanCountPanel from './components/BeanCountPanel'
import ExportPanel from './components/ExportPanel'
import EditPixelModal from './components/EditPixelModal'
import mardRaw from './palettes/mard.json'
import cocoRaw from './palettes/coco.json'
import manmanRaw from './palettes/manman.json'
import panpanRaw from './palettes/panpan.json'
import mixiaowoRaw from './palettes/mixiaowo.json'
import perlerRaw from './palettes/perler.json'
import hamaRaw from './palettes/hama.json'
import artkalRaw from './palettes/artkal.json'

const paletteMap: Record<PaletteBrand, PaletteColor[]> = {
  MARD: mardRaw,
  COCO: cocoRaw,
  漫漫: manmanRaw,
  盼盼: panpanRaw,
  咪小窝: mixiaowoRaw,
  Perler: perlerRaw,
  Hama: hamaRaw,
  Artkal: artkalRaw,
}

const defaultConfig: Config = {
  brand: 'MARD',
  gridW: 48,
  gridH: 48,
  maxColorCount: 16,
  denoiseEnable: true,
  denoiseThreshold: 12,
  removeBg: true,
  showGrid: true,
  showCode: true,
}

export default function App() {
  const [cfg, setCfg] = useState<Config>(defaultConfig)
  const [grid, setGrid] = useState<Grid | null>(null)
  const [editingPos, setEditingPos] = useState<{x:number,y:number}|null>(null)
  const canvasRef = useRef<HTMLCanvasElement>(null)

  const onChangeConfig = (patch: Partial<Config>) => {
    setCfg(prev => ({ ...prev, ...patch }))
  }

  const handleCellEdit = (x: number, y: number, c: PaletteColor | null) => {
    if (!grid) return
    const next = grid.map(row => row.map(cell => ({...cell})))
    next[y][x].color = c
    setGrid(next)
    setEditingPos(null)
  }

  return (
    <div className="max-w-7xl mx-auto p-4">
      <h1 className="text-2xl font-bold mb-4">拼豆图纸生成器</h1>
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <div>
          <ConfigPanel cfg={cfg} onChange={onChangeConfig} />
        </div>
        <div className="lg:col-span-2">
          <PreviewCanvas
            ref={canvasRef}
            result={grid ? { grid, beanStats: [] } : null}
            cfg={cfg}
            srcImg={null}
            onCellClick={setEditingPos}
          />
          <ExportPanel result={grid ? { grid, beanStats: [] } : null} cfg={cfg} canvasRef={canvasRef} />
        </div>
        <div>
          <BeanCountPanel stats={null} />
        </div>
      </div>
      {editingPos && (
        <EditPixelModal
          x={editingPos.x}
          y={editingPos.y}
          palette={paletteMap[cfg.brand]}
          onSelect={handleCellEdit}
          onClose={()=>setEditingPos(null)}
        />
      )}
    </div>
  )
}
EOF

# src/components/ConfigPanel.tsx
cat > src/components/ConfigPanel.tsx <<'EOF'
import React from 'react'
import { Config, PaletteBrand } from '../types'

const brands: PaletteBrand[] = ['MARD','COCO','漫漫','盼盼','咪小窝','Perler','Hama','Artkal']
const presetSizes = [
  { label: '29×29', w:29, h:29 },
  { label: '48×48', w:48, h:48 },
  { label: '60×60', w:60, h:60 },
]
const colorOptions = [
  { label: '不限', value: null },
  { label: '8色', value:8 },
  { label: '12色', value:12 },
  { label: '16色', value:16 },
  { label: '24色', value:24 },
  { label: '32色', value:32 },
]

interface Props {
  cfg: Config
  onChange: (patch: Partial<Config>) => void
}
export default function ConfigPanel({cfg, onChange}: Props){
  return (
    <div className="space-y-4">
      <h3 className="font-bold text-lg">参数设置</h3>

      <div>
        <label className="block text-sm font-medium mb-1">拼豆品牌</label>
        <select
          className="w-full border rounded px-2 py-1"
          value={cfg.brand}
          onChange={e=>onChange({brand: e.target.value as PaletteBrand})}
        >
          {brands.map(b=><option key={b} value={b}>{b}</option>)}
        </select>
      </div>

      <div>
        <label className="block text-sm font-medium mb-1">网格尺寸</label>
        <div className="flex gap-2 mb-1">
          {presetSizes.map(s=>(
            <button
              key={s.label}
              className={`px-2 py-1 rounded border text-sm ${cfg.gridW===s.w && cfg.gridH===s.h ? 'bg-amber-200 border-amber-500' : ''}`}
              onClick={()=>onChange({gridW:s.w, gridH:s.h})}
            >
              {s.label}
            </button>
          ))}
        </div>
        <div className="flex gap-2 items-center">
          <input
            type="number" min={4} max={150}
            className="w-full border rounded px-2 py-1"
            value={cfg.gridW}
            onChange={e=>{
              const v = Math.min(150, Math.max(4, Number(e.target.value)))
              onChange({gridW:v, gridH:v})
            }}
          />
          <span className="text-sm">自定义</span>
        </div>
      </div>

      <div>
        <label className="block text-sm font-medium mb-1">颜色数量上限</label>
        <select
          className="w-full border rounded px-2 py-1"
          value={cfg.maxColorCount ?? 'null'}
          onChange={e=>{
            const v = e.target.value === 'null' ? null : Number(e.target.value)
            onChange({maxColorCount: v})
          }}
        >
          {colorOptions.map(o=>(
            <option key={String(o.value)} value={o.value ?? 'null'}>{o.label}</option>
          ))}
        </select>
      </div>

      <div>
        <label className="flex items-center gap-2 text-sm">
          <input
            type="checkbox" checked={cfg.denoiseEnable}
            onChange={e=>onChange({denoiseEnable: e.target.checked})}
          />
          开启杂色清理
        </label>
        {cfg.denoiseEnable && (
          <div className="mt-1">
            <span className="text-xs">相似度阈值：{cfg.denoiseThreshold}</span>
            <input
              type="range" min={1} max={30} step={1}
              className="w-full"
              value={cfg.denoiseThreshold}
              onChange={e=>onChange({denoiseThreshold: Number(e.target.value)})}
            />
          </div>
        )}
      </div>

      <div>
        <label className="flex items-center gap-2 text-sm">
          <input
            type="checkbox" checked={cfg.removeBg}
            onChange={e=>onChange({removeBg: e.target.checked})}
          />
          去除透明背景
        </label>
      </div>

      <div>
        <label className="flex items-center gap-2 text-sm">
          <input
            type="checkbox" checked={cfg.showGrid}
            onChange={e=>onChange({showGrid: e.target.checked})}
          />
          显示网格线
        </label>
      </div>

      <div>
        <label className="flex items-center gap-2 text-sm">
          <input
            type="checkbox" checked={cfg.showCode}
            onChange={e=>onChange({showCode: e.target.checked})}
          />
          格子内标注色号
        </label>
      </div>
    </div>
  )
}
EOF

# src/components/PreviewCanvas.tsx
cat > src/components/PreviewCanvas.tsx <<'EOF'
import React, { useRef, useEffect, forwardRef } from 'react'
import { Config } from '../types'

interface GridResult {
  grid: {color: {hex:string, code:string} | null}[][]
}
interface Props {
  result: GridResult | null
  cfg: Config
  srcImg: HTMLImageElement | null
  onCellClick: (pos:{x:number,y:number})=>void
}
export const PreviewCanvas = forwardRef<HTMLCanvasElement, Props>(({result, cfg, onCellClick}, ref) => {
  const canvasDraftRef = useRef<HTMLCanvasElement>(null)
  const canvasBeanRef = useRef<HTMLCanvasElement>(null)

  useEffect(()=>{
    if(!result) return
    const {grid} = result
    const cellSize = 24
    const w = cfg.gridW * cellSize
    const h = cfg.gridH * cellSize

    const draftCvs = canvasDraftRef.current
    if(!draftCvs) return
    draftCvs.width = w
    draftCvs.height = h
    const dCtx = draftCvs.getContext('2d')!
    dCtx.clearRect(0,0,w,h)

    for(let y=0; y<cfg.gridH; y++){
      for(let x=0; x<cfg.gridW; x++){
        const cell = grid[y][x]
        const px = x * cellSize
        const py = y * cellSize
        if(cell.color){
          dCtx.fillStyle = cell.color.hex
          dCtx.fillRect(px, py, cellSize, cellSize)
        }else{
          dCtx.fillStyle = '#ffffff'
          dCtx.fillRect(px, py, cellSize, cellSize)
        }
      }
    }
    if(cfg.showGrid){
      for(let y=0; y<=cfg.gridH; y++){
        dCtx.lineWidth = y %10 ===0 ? 2 : 0.5
        dCtx.strokeStyle = '#333'
        dCtx.beginPath()
        dCtx.moveTo(0, y*cellSize)
        dCtx.lineTo(w, y*cellSize)
        dCtx.stroke()
      }
      for(let x=0; x<=cfg.gridW; x++){
        dCtx.lineWidth = x %10 ===0 ? 2 : 0.5
        dCtx.strokeStyle = '#333'
        dCtx.beginPath()
        dCtx.moveTo(x*cellSize, 0)
        dCtx.lineTo(x*cellSize, h)
        dCtx.stroke()
      }
    }
    if(cfg.showCode){
      dCtx.fillStyle="#000"
      dCtx.font="10px sans-serif"
      dCtx.textAlign="center"
      dCtx.textBaseline="middle"
      for(let y=0; y<cfg.gridH; y++){
        for(let x=0; x<cfg.gridW; x++){
          const cell = grid[y][x]
          if(!cell.color) continue
          const cx = x*cellSize + cellSize/2
          const cy = y*cellSize + cellSize/2
          dCtx.fillText(cell.color.code, cx, cy)
        }
      }
    }

    const beanCvs = canvasBeanRef.current
    if(!beanCvs) return
    beanCvs.width = w
    beanCvs.height = h
    const bCtx = beanCvs.getContext('2d')!
    bCtx.clearRect(0,0,w,h)
    const r = cellSize / 2 - 3
    const holeR = r * 0.35
    for(let y=0; y<cfg.gridH; y++){
      for(let x=0; x<cfg.gridW; x++){
        const cell = grid[y][x]
        if(!cell.color) continue
        const cx = x*cellSize + cellSize/2
        const cy = y*cellSize + cellSize/2
        bCtx.fillStyle = cell.color.hex
        bCtx.beginPath()
        bCtx.arc(cx, cy, r, 0, Math.PI*2)
        bCtx.fill()
        bCtx.fillStyle="#222"
        bCtx.beginPath()
        bCtx.arc(cx, cy, holeR, 0, Math.PI*2)
        bCtx.fill()
      }
    }
  }, [result, cfg])

  const handleCanvasClick = (e: React.MouseEvent<HTMLCanvasElement>)=>{
    if(!result) return
    const cvs = canvasDraftRef.current
    if(!cvs) return
    const rect = cvs.getBoundingClientRect()
    const mx = e.clientX - rect.left
    const my = e.clientY - rect.top
    const cellSize = 24
    const gx = Math.floor(mx / cellSize)
    const gy = Math.floor(my / cellSize)
    if(gx >=0 && gx < cfg.gridW && gy >=0 && gy < cfg.gridH){
      onCellClick({x:gx, y:gy})
    }
  }

  return (
    <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
      <div>
        <p className="font-medium mb-2">📐 拼豆图纸（可点击格子修改）</p>
        <canvas ref={canvasDraftRef} onClick={handleCanvasClick} className="border rounded max-w-full cursor-pointer"/>
      </div>
      <div>
        <p className="font-medium mb-2">🟤 成品预览效果</p>
        <canvas ref={canvasBeanRef} className="border rounded max-w-full"/>
      </div>
    </div>
  )
})
EOF

# src/components/BeanCountPanel.tsx
cat > src/components/BeanCountPanel.tsx <<'EOF'
import React from 'react'
import { PaletteColor } from '../types'
interface StatItem {
  color: PaletteColor
  count: number
}
interface Props {
  stats: StatItem[] | undefined
}
export default function BeanCountPanel({stats}: Props){
  if(!stats) return <div className="text-gray-500">上传图片生成后显示用料清单</div>
  const list = [...stats].sort((a,b)=>b.count - a.count)
  const total = list.reduce((s,item)=> s + item.count, 0)
  return (
    <div>
      <h3 className="font-bold text-lg mb-2">用料清单</h3>
      <p className="mb-2">总颗数：<span className="font-bold text-amber-600">{total}</span></p>
      <div className="space-y-1 max-h-[600px] overflow-auto">
        {list.map((item, idx)=>{
          const c = item.color
          return (
            <div key={idx} className="flex items-center gap-2 text-sm">
              <span className="inline-block w-5 h-5 rounded border" style={{backgroundColor:c.hex}}/>
              <span>{c.code} {c.name}</span>
              <span className="ml-auto font-medium">×{item.count}</span>
            </div>
          )
        })}
      </div>
    </div>
  )
}
EOF

# src/utils/exportCsv.ts
cat > src/utils/exportCsv.ts <<'EOF'
import { PaletteColor } from '../types'
interface StatItem { color: PaletteColor; count: number }
export function exportCsv(stats: StatItem[]){
  const rows: string[] = ['色号,名称,色值,数量']
  for(const item of stats){
    const c = item.color
    rows.push(`${c.code},${c.name},${c.hex},${item.count}`)
  }
  const blob = new Blob([rows.join('\n')], {type:'text/csv;charset=utf-8;'})
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = '拼豆清单.csv'
  a.click()
  URL.revokeObjectURL(url)
}
EOF

# src/utils/exportHtml.ts
cat > src/utils/exportHtml.ts <<'EOF'
import { Config, PaletteColor } from '../types'
type Grid = {color: PaletteColor|null}[][]
interface StatItem { color: PaletteColor; count: number }
export function exportOfflineHtml(grid: Grid, cfg: Config, stats: StatItem[]){
  const cellSize = 16
  let cellsHtml = ''
  for(let y=0; y<cfg.gridH; y++){
    for(let x=0; x<cfg.gridW; x++){
      const p = grid[y][x]
      const bg = p.color ? p.color.hex : '#fff'
      const label = p.color ? p.color.code : ''
      cellsHtml += `<div style="width:${cellSize}px;height:${cellSize}px;background:${bg};border:1px #aaa solid;display:flex;align-items:center;justify-content:center;font-size:8px">${label}</div>`
    }
  }
  const total = stats.reduce((s,i)=>s+i.count,0)
  let listHtml = ''
  for(const item of stats){
    const c = item.color
    listHtml += `<div><span style="display:inline-block;width:12px;height:12px;background:${c.hex};margin-right:4px"></span>${c.code} ${c.name} ×${item.count}</div>`
  }
  const html = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<title>拼豆图纸 ${cfg.brand} ${cfg.gridW}×${cfg.gridH}</title>
<style>
.wrap{display:grid;grid-template-columns:repeat(${cfg.gridW}, ${cellSize}px);gap:0}
</style>
</head>
<body>
<h2>${cfg.brand} ${cfg.gridW}×${cfg.gridH}｜总豆量 ${total}</h2>
<div class="wrap">${cellsHtml}</div>
<h3>用料清单</h3>
${listHtml}
</body>
</html>`
  const blob = new Blob([html], {type:'text/html;charset=utf-8'})
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = '拼豆离线图纸.html'
  a.click()
  URL.revokeObjectURL(url)
}
EOF

# src/utils/exportPng.ts
cat > src/utils/exportPng.ts <<'EOF'
export function exportPng(canvas: HTMLCanvasElement | null){
  if(!canvas) return
  const a = document.createElement('a')
  a.href = canvas.toDataURL('image/png')
  a.download = '拼豆图纸.png'
  a.click()
}
EOF

# src/utils/exportPdf.ts
cat > src/utils/exportPdf.ts <<'EOF'
import { PDFDocument, rgb } from 'pdf-lib'
import { Config, PaletteColor } from '../types'
type Grid = {color: PaletteColor|null}[][]
interface StatItem { color: PaletteColor; count: number }
export async function exportPdf(grid: Grid, cfg: Config, stats: StatItem[]) {
  const pdfDoc = await PDFDocument.create()
  const page = pdfDoc.addPage([595, 842])
  const { width, height } = page.getSize()
  const margin = 40
  const cellSize = Math.min((width - margin*2)/cfg.gridW, (height - margin*2 - 120)/cfg.gridH)
  for(let y=0; y<cfg.gridH; y++){
    for(let x=0; x<cfg.gridW; x++){
      const cell = grid[y][x]
      const color = cell.color
      const px = margin + x * cellSize
      const py = height - margin - (y+1)*cellSize
      if(color){
        const r = parseInt(color.hex.slice(1,3),16)/255
        const g = parseInt(color.hex.slice(3,5),16)/255
        const b = parseInt(color.hex.slice(5,7),16)/255
        page.drawRectangle({x:px,y:py,width:cellSize,height:cellSize, color: rgb(r,g,b)})
      }
      page.drawRectangle({x:px,y:py,width:cellSize,height:cellSize, borderColor: rgb(0,0,0), borderWidth:0.4})
    }
  }
  page.drawText(`${cfg.brand} ${cfg.gridW}×${cfg.gridH}`, {x:margin, y: height - 20, size:12})
  const pdfBytes = await pdfDoc.save()
  return pdfBytes
}
EOF

# src/components/ExportPanel.tsx
cat > src/components/ExportPanel.tsx <<'EOF'
import React from 'react'
import { Config, PaletteColor } from '../types'
import { exportCsv } from '../utils/exportCsv'
import { exportOfflineHtml } from '../utils/exportHtml'
import { exportPng } from '../utils/exportPng'
import { exportPdf } from '../utils/exportPdf'
type Grid = {color: PaletteColor|null}[][]
interface StatItem { color: PaletteColor; count: number }
interface Props {
  result: {grid: Grid, beanStats: StatItem[]} | null
  cfg: Config
  canvasRef: React.RefObject<HTMLCanvasElement>
}
export default function ExportPanel({result, cfg, canvasRef}: Props){
  const handlePdf = async ()=>{
    if(!result) return
    const buf = await exportPdf(result.grid, cfg, result.beanStats)
    const blob = new Blob([buf], {type:'application/pdf'})
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = '拼豆打印图纸.pdf'
    a.click()
    URL.revokeObjectURL(url)
  }
  return (
    <div className="mt-6">
      <h3 className="font-bold text-lg mb-2">导出</h3>
      <div className="grid grid-cols-2 gap-2">
        <button disabled={!result} onClick={()=>exportPng(canvasRef.current)} className="bg-amber-500 text-white py-2 rounded disabled:opacity-40">导出PNG图纸</button>
        <button disabled={!result} onClick={handlePdf} className="bg-amber-500 text-white py-2 rounded disabled:opacity-40">导出PDF打印版</button>
        <button disabled={!result} onClick={()=>result && exportCsv(result.beanStats)} className="bg-amber-500 text-white py-2 rounded disabled:opacity-40">导出CSV清单</button>
        <button disabled={!result} onClick={()=>result && exportOfflineHtml(result.grid, cfg, result.beanStats)} className="bg-amber-500 text-white py-2 rounded disabled:opacity-40">导出离线HTML</button>
      </div>
    </div>
  )
}
EOF

# src/components/EditPixelModal.tsx
cat > src/components/EditPixelModal.tsx <<'EOF'
import React from 'react'
import { PaletteColor } from '../types'

interface Props {
  x: number
  y: number
  palette: PaletteColor[]
  onSelect: (x:number,y:number,c:PaletteColor|null)=>void
  onClose: ()=>void
}
export default function EditPixelModal({x,y,palette,onSelect,onClose}: Props){
  return (
    <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50" onClick={onClose}>
      <div className="bg-white p-4 rounded-lg max-w-lg max-h-[80vh] overflow-auto" onClick={e=>e.stopPropagation()}>
        <h3 className="font-bold mb-3">修改格子 ({x},{y})</h3>
        <button onClick={()=>onSelect(x,y,null)} className="border px-2 py-1 rounded mb-3 block">设为透明</button>
        <div className="grid grid-cols-6 gap-2">
          {palette.map(c=>(
            <button
              key={c.code}
              onClick={()=>onSelect(x,y,c)}
              className="h-8 rounded border flex items-center justify-center text-xs"
              style={{backgroundColor:c.hex}}
              title={`${c.code} ${c.name}`}
            >
              {c.code}
            </button>
          ))}
        </div>
        <button onClick={onClose} className="mt-4 w-full border py-2 rounded">关闭</button>
      </div>
    </div>
  )
}
EOF

# 样色色板（先放测试色，后续可以替换完整色表）
cat > src/palettes/mard.json <<'EOF'
[
  {"code":"M01","name":"奶白","hex":"#FFFFFF","rgb":[255,255,255]},
  {"code":"M02","name":"黑色","hex":"#222222","rgb":[34,34,34]},
  {"code":"M03","name":"大红","hex":"#D62828","rgb":[214,40,40]}
]
EOF
cp src/palettes/mard.json src/palettes/coco.json
cp src/palettes/mard.json src/palettes/manman.json
cp src/palettes/mard.json src/palettes/panpan.json
cp src/palettes/mard.json src/palettes/mixiaowo.json
cp src/palettes/mard.json src/palettes/perler.json
cp src/palettes/mard.json src/palettes/hama.json
cp src/palettes/mard.json src/palettes/artkal.json

echo "✅ 所有文件生成完毕！"
echo "👉 接下来执行：npm install"

