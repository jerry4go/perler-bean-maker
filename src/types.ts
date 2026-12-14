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
