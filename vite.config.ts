import { defineConfig } from 'vite'
import opal from 'vite-plugin-opal'

export default defineConfig({
  plugins: [
    opal({
      loadPaths: ['./app'],
      sourceMap: true,
      // npm scripts already enter Bundler. Calling Ruby directly also preserves
      // the compiler's multiline argument on Windows.
      useBundler: false
    })
  ]
})
