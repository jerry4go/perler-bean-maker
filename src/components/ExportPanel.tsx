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
