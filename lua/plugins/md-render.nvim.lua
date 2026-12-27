return {
  'delphinus/md-render.nvim',
  branch = 'main',
  commit = '6ac73bad53b84395a706512fbdf88b3c38b05339',
  pin = true,
  cmd = 'MdRender',
  keys = {
    { '<leader>mr', '<cmd>MdRender toggle<cr>', desc = 'Toggle Markdown render' },
  },
  config = function()
    -- Let the preview follow the window width instead of stopping at 80 columns.
    vim.g.md_render_max_width = 10000
    require('md_render_mmdr').setup()
    require('md-render.text_size').setup { enabled = false }
  end,
}
