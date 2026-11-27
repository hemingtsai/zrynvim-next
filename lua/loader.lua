-- loader.lua
-- lazy.nvim 引导、插件加载与原生配置（LSP、诊断等）加载入口

local stdpath = vim.fn.stdpath
local uv = vim.uv or vim.loop

-- 递归收集目录下的所有 Lua 模块名
local function collect_modules(dir, base)
    local modules = {}
    local handle = uv.fs_scandir(dir)
    if not handle then
        return modules
    end

    while true do
        local name, kind = uv.fs_scandir_next(handle)
        if not name then
            break
        end

        if kind == "directory" then
            vim.list_extend(modules, collect_modules(dir .. "/" .. name, base .. "." .. name))
        elseif name:sub(-4) == ".lua" then
            modules[#modules + 1] = base .. "." .. name:sub(1, -5)
        end
    end

    return modules
end

-- 加载原生配置（非插件）：code/configs 与 tools/configs 下所有 .lua 文件
local function load_native_configs()
    local config_root = stdpath("config") .. "/lua"
    for _, base in ipairs({ "code.configs", "tools.configs" }) do
        local dir = config_root .. "/" .. (base:gsub("%.", "/"))
        for _, mod in ipairs(collect_modules(dir, base)) do
            local ok, err = pcall(require, mod)
            if not ok then
                vim.notify(("加载配置 %s 失败: %s"):format(mod, err), vim.log.levels.ERROR)
            end
        end
    end
end

local function setup_plugins()
    local lazypath = stdpath("data") .. "/lazy/lazy.nvim"

    if not uv.fs_stat(lazypath) then
        vim.fn.system({
            "git",
            "clone",
            "--filter=blob:none",
            "https://github.com/folke/lazy.nvim.git",
            "--branch=stable",
            lazypath,
        })
    end

    vim.opt.rtp:prepend(lazypath)

    require("lazy").setup({
        spec = {
            { import = "code.plugins" },
            { import = "tools.plugins" },
        },
        install = { colorscheme = { "catppuccin" } },
        checker = { enabled = true },
    })
end

setup_plugins()
-- 必须在 lazy.setup 之后加载，以便 require 到懒加载插件的模块（如 mason-registry）
load_native_configs()
