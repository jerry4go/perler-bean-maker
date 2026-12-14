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
