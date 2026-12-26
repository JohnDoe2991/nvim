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
    require('md_render_mmdr').setup()
    require('md-render.text_size').setup { enabled = false }
  end,
}
