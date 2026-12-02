if SERVER then return end

function blue_prints.delete_blueprint(provided_path)
    if not string.match(provided_path, "%.txt$") then
        provided_path = provided_path .. ".txt"
    end

    local file_path = blue_prints.normalizePath(blue_prints.save_path .. "/" .. provided_path)

    if File.Exists(file_path) then
        local success = pcall(File.Delete, file_path)
        if success then
            print("File deleted successfully.")
        else
            local alt_path = file_path:gsub("LocalMods/", "local_mods/")
            success = pcall(File.Delete, alt_path)
            if success then
                print("File deleted successfully.")
            else
                print("Error deleting file")
            end
        end
    else
        print("file not found")
        print("saved designs:")
        blue_prints.print_all_saved_files()
    end
end
