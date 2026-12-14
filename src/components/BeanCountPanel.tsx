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
