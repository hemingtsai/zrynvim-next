-- lua/code/plugins/mason.lua
-- LSP 工具安装器：运行 :Mason 手动安装服务器
-- 官方建议尽早 setup，因此不在此处做懒加载
return {
    "mason-org/mason.nvim",
    build = ":MasonUpdate",
    opts = {
        PATH = "prepend",
    },
}
