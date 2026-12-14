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
