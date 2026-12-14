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
