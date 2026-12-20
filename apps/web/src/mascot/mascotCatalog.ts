import type { MascotPreference, Mood } from '@spendly/api-client'

export type MascotCharacter = MascotPreference['character']
export type MascotColorHex = MascotPreference['color']
export type MascotPose = 'feliz' | 'tranquilo' | 'preocupado' | 'triste' | 'comemorando' | 'moeda' | 'acenando'
export type CouplePose = 'feliz' | 'tranquilo' | 'preocupado' | 'comemorando' | 'meta' | 'planejando'

export const characters: { value: MascotCharacter; label: string; description: string }[] = [
  { value: 'PENNY', label: 'Penny', description: 'A gata lilás, carinhosa e atenta.' },
  { value: 'MAX', label: 'Max', description: 'O gato creme com manchas azuis, calmo e brincalhão.' },
]

export const mascotColors: { hex: MascotColorHex; folder: string; label: string; token: string }[] = [
  { hex: '#7058C8', folder: 'purple', label: 'Roxo', token: '--mascot-purple' },
  { hex: '#A99AE8', folder: 'lilac', label: 'Lilás', token: '--mascot-lilac' },
  { hex: '#5487CC', folder: 'blue', label: 'Azul', token: '--mascot-blue' },
  { hex: '#70C6A5', folder: 'mint', label: 'Menta', token: '--mascot-mint' },
  { hex: '#F4C56E', folder: 'soft-yellow', label: 'Amarelo suave', token: '--mascot-soft-yellow' },
  { hex: '#EF858C', folder: 'coral', label: 'Coral', token: '--mascot-coral' },
]

export const defaultMascot: MascotPreference = { character: 'PENNY', color: '#A99AE8' }

export function colorFolder(hex: string): string {
  return mascotColors.find((color) => color.hex.toLowerCase() === hex.toLowerCase())?.folder ?? 'lilac'
}

export function mascotImage(mascot: MascotPreference, pose: MascotPose): string {
  return `/mascots/${mascot.character.toLowerCase()}/${colorFolder(mascot.color)}/${pose}.webp`
}

export function coupleImage(pose: CouplePose): string {
  return `/mascots/casal/${pose}.webp`
}

export const moodPoses: Record<Mood['mood'], MascotPose> = {
  VERY_HAPPY: 'comemorando',
  CALM: 'tranquilo',
  WORRIED: 'preocupado',
  SAD: 'triste',
}

export const coupleMoodPoses: Record<Mood['mood'], CouplePose> = {
  VERY_HAPPY: 'comemorando',
  CALM: 'tranquilo',
  WORRIED: 'preocupado',
  SAD: 'preocupado',
}

export const moodLabels: Record<Mood['mood'], string> = {
  VERY_HAPPY: 'Muito feliz',
  CALM: 'Tranquilo',
  WORRIED: 'Preocupado',
  SAD: 'Tristinho',
}
