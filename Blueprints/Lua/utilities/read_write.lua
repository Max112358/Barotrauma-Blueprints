if SERVER then return end

function blue_prints.normalizePath(path)
    path = path:gsub("\\", "/")
    path = path:gsub("//+", "/")
    path = path:gsub("/$", "")
    return path
end

function blue_prints.safeFileOperation(operation, ...)
    local success, result = pcall(operation, ...)
    if not success then
        print("File operation failed: " .. tostring(result))
        return nil
    end
    return result
end

-- Sandbox-safe file reading using Barotrauma's File API
function blue_prints.readFileContents(path)
    path = blue_prints.normalizePath(path)

    if File.Exists(path) then
        local success, content = pcall(File.Read, path)
        if success and content then return content end
    end

    local alt_path = path:gsub("LocalMods/", "local_mods/")
    if File.Exists(alt_path) then
        local success, content = pcall(File.Read, alt_path)
        if success and content then return content end
    end

    return nil
end

function blue_prints.checkDirectory(path)
    path = blue_prints.normalizePath(path)

    if not File.DirectoryExists(path) then
        local success = blue_prints.safeFileOperation(File.CreateDirectory, path)
        if not success then
            local alt_path = path:gsub("LocalMods/", "local_mods/")
            success = blue_prints.safeFileOperation(File.CreateDirectory, alt_path)
            if not success then
                print("Failed to create directory: " .. path)
                return false
            end
        end
    end
    return true
end

function blue_prints.getFiles(path)
    path = blue_prints.normalizePath(path)

    local success, files = pcall(function () return File.GetFiles(path) end)
    if success and files and #files > 0 then
        return files
    end

    success, files = pcall(function ()
        return File.GetFiles(path:gsub("LocalMods/", "local_mods/"))
    end)
    if success and files and #files > 0 then
        return files
    end

    return {}
end

-- Sandbox-safe file writing using Barotrauma's File API
function blue_prints.writeFile(path, content)
    path = blue_prints.normalizePath(path)
    path = path:gsub("%s", "_")

    local success, err = pcall(File.Write, path, content)
    if success then
        return true
    end

    print("Failed to write file: " .. path .. " with error: " .. tostring(err))

    local alt_path = path:gsub("LocalMods/", "local_mods/")
    success, err = pcall(File.Write, alt_path, content)
    if success then
        return true
    end

    print("Failed to write file: " .. alt_path .. " with error: " .. tostring(err))
    return false
end

function blue_prints.printSystemInfo()
    print("Save path: " .. blue_prints.save_path)
    print("Normalized save path: " .. blue_prints.normalizePath(blue_prints.save_path))
end

function blue_prints.createFolder(folderPath)
    folderPath = blue_prints.normalizePath(folderPath)

    if not File.DirectoryExists(folderPath) then
        local success = blue_prints.safeFileOperation(File.CreateDirectory, folderPath)
        if not success then
            local alt_path = folderPath:gsub("LocalMods/", "local_mods/")
            success = blue_prints.safeFileOperation(File.CreateDirectory, alt_path)
            if not success then
                print("Failed to create folder: " .. folderPath)
                return false
            end
        end
    end
    return true
end

function blue_prints.saveWithFolder(provided_path, folder, content)
    if not provided_path or not folder or not content then
        print("Error: Missing required parameters for save")
        return false
    end

    local fullPath
    if folder == "[Root Directory]" then
        fullPath = blue_prints.save_path
    else
        folder = folder:gsub("[^%w%s%-_]", "")
        folder = folder:gsub("%s+", "_")
        fullPath = blue_prints.normalizePath(blue_prints.save_path .. "/" .. folder)
    end

    if not blue_prints.createFolder(fullPath) then
        print("Error: Could not create or access folder: " .. folder)
        return false
    end

    if not string.match(provided_path, "%.txt$") then
        provided_path = provided_path .. ".txt"
    end

    local file_path = blue_prints.normalizePath(fullPath .. "/" .. provided_path)

    if blue_prints.writeFile(file_path, content) then
        print("Blueprint saved to " .. file_path)
        return true
    else
        print("Error: Could not save blueprint")
        return false
    end
end

function blue_prints.ensureBaseDirectory()
    local basePath = blue_prints.normalizePath(blue_prints.save_path)
    if not File.DirectoryExists(basePath) then
        local success = blue_prints.safeFileOperation(File.CreateDirectory, basePath)
        if not success then
            local alt_path = basePath:gsub("LocalMods/", "local_mods/")
            success = blue_prints.safeFileOperation(File.CreateDirectory, alt_path)
            if not success then
                print("Failed to create base directory: " .. basePath)
                return false
            end
        end
    end
    return true
end

function blue_prints.getFolders(path)
    if not blue_prints.ensureBaseDirectory() then
        return {}
    end

    path = blue_prints.normalizePath(path)

    local folders = {}
    local success = pcall(function ()
        folders = File.GetDirectories(path)
    end)

    if not success or not folders or #folders == 0 then
        local alt_path = path:gsub("LocalMods/", "local_mods/")
        success = pcall(function ()
            folders = File.GetDirectories(alt_path)
        end)
    end

    return folders or {}
end

function blue_prints.getFolderList()
    local folders = blue_prints.getFolders(blue_prints.save_path)
    local folderNames = { "[Root Directory]" }

    for _, fullPath in pairs(folders) do
        local folderName = fullPath:match("([^/\\]+)$")
        if folderName then
            table.insert(folderNames, folderName)
        end
    end

    return folderNames
end

function blue_prints.createNewFolder(folderName)
    if not blue_prints.ensureBaseDirectory() then
        return false, "Cannot create base directory"
    end

    if not folderName or folderName == "" then
        return false, "Invalid folder name"
    end

    folderName = folderName:gsub("[^%w%s%-_]", ""):gsub("%s+", "_")
    local folderPath = blue_prints.normalizePath(blue_prints.save_path .. "/" .. folderName)

    if File.DirectoryExists(folderPath) then
        return false, "Folder already exists"
    end

    if blue_prints.createFolder(folderPath) then
        return true, folderName
    else
        return false, "Failed to create folder"
    end
end

function blue_prints.getDirectories(path)
    path = blue_prints.normalizePath(path)

    local success, dirs = pcall(function () return File.GetDirectories(path) end)
    if success and dirs and #dirs > 0 then
        return dirs
    end

    success, dirs = pcall(function ()
        return File.GetDirectories(path:gsub("LocalMods/", "local_mods/"))
    end)
    if success and dirs and #dirs > 0 then
        return dirs
    end

    return {}
end
