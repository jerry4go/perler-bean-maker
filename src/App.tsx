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
