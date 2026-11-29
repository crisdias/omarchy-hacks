export type ModelName = string | null

declare module 'claude-code' {
  interface PluginState {
    'model-corner': { model: ModelName }
  }
}
