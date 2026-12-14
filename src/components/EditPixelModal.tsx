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
