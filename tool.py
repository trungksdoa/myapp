import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext
from tkinterdnd2 import DND_FILES, TkinterDnD
import os
from pathlib import Path
from datetime import datetime

class FileMergerApp:
    def __init__(self, root):
        self.root = root
        self.root.title("File & Folder Merger Tool")
        self.root.geometry("900x700")
        self.root.configure(bg="#f0f0f0")
        
        self.files_to_merge = []
        self.file_extensions = ['.dart', '.java', '.py', '.js', '.ts', '.xml', '.json', '.yaml', '.yml', '.txt', '.md']
        
        # Title
        title_label = tk.Label(
            root, 
            text="📁 File & Folder Merger Tool", 
            font=("Arial", 20, "bold"),
            bg="#f0f0f0",
            fg="#333"
        )
        title_label.pack(pady=15)
        
        # Instruction
        instruction_label = tk.Label(
            root,
            text="Kéo thả file HOẶC folder vào đây\n(Folder sẽ quét tất cả file bên trong)",
            font=("Arial", 11),
            bg="#f0f0f0",
            fg="#666"
        )
        instruction_label.pack()
        
        # Drop zone
        self.drop_zone = tk.Label(
            root,
            text="🖱️ Kéo thả FILE hoặc FOLDER vào đây\n\n"
                 "📂 Folder → Quét tất cả file bên trong\n"
                 "📄 File → Thêm trực tiếp\n\n"
                 "(hoặc click để chọn)",
            font=("Arial", 13),
            bg="#e3f2fd",
            fg="#1976d2",
            relief="solid",
            borderwidth=2,
            width=70,
            height=8
        )
        self.drop_zone.pack(pady=15, padx=20, fill="both", expand=True)
        
        # Register drag and drop
        self.drop_zone.drop_target_register(DND_FILES)
        self.drop_zone.dnd_bind('<<Drop>>', self.on_drop)
        self.drop_zone.bind('<Button-1>', self.browse_files_or_folders)
        
        # Filter options
        filter_frame = tk.Frame(root, bg="#f0f0f0")
        filter_frame.pack(pady=10, padx=20, fill="x")
        
        tk.Label(
            filter_frame,
            text="🔍 File extensions:",
            font=("Arial", 10, "bold"),
            bg="#f0f0f0"
        ).pack(side="left", padx=5)
        
        self.extension_entry = tk.Entry(
            filter_frame,
            font=("Courier", 10),
            width=50
        )
        self.extension_entry.insert(0, ", ".join(self.file_extensions))
        self.extension_entry.pack(side="left", padx=5)
        
        tk.Button(
            filter_frame,
            text="Áp dụng",
            command=self.update_extensions,
            bg="#2196f3",
            fg="white",
            font=("Arial", 9, "bold"),
            padx=10
        ).pack(side="left", padx=5)
        
        # File list display
        list_frame = tk.Frame(root, bg="#f0f0f0")
        list_frame.pack(pady=10, padx=20, fill="both", expand=True)
        
        tk.Label(
            list_frame,
            text="📋 Danh sách file (click để xem đường dẫn đầy đủ):",
            font=("Arial", 11, "bold"),
            bg="#f0f0f0"
        ).pack(anchor="w")
        
        # Scrollbar
        scrollbar = tk.Scrollbar(list_frame)
        scrollbar.pack(side="right", fill="y")
        
        self.file_listbox = tk.Listbox(
            list_frame,
            font=("Courier", 9),
            height=10,
            selectmode=tk.MULTIPLE,
            yscrollcommand=scrollbar.set
        )
        self.file_listbox.pack(fill="both", expand=True, pady=5)
        self.file_listbox.bind('<Double-Button-1>', self.show_full_path)
        
        scrollbar.config(command=self.file_listbox.yview)
        
        # Buttons frame
        button_frame = tk.Frame(root, bg="#f0f0f0")
        button_frame.pack(pady=10)
        
        tk.Button(
            button_frame,
            text="📂 Thêm Folder",
            command=self.browse_folder,
            bg="#9c27b0",
            fg="white",
            font=("Arial", 10, "bold"),
            padx=15,
            pady=8
        ).pack(side="left", padx=5)
        
        tk.Button(
            button_frame,
            text="📄 Thêm File",
            command=self.browse_files,
            bg="#00bcd4",
            fg="white",
            font=("Arial", 10, "bold"),
            padx=15,
            pady=8
        ).pack(side="left", padx=5)
        
        tk.Button(
            button_frame,
            text="🗑️ Xóa đã chọn",
            command=self.remove_selected,
            bg="#f44336",
            fg="white",
            font=("Arial", 10, "bold"),
            padx=15,
            pady=8
        ).pack(side="left", padx=5)
        
        tk.Button(
            button_frame,
            text="🧹 Xóa tất cả",
            command=self.clear_all,
            bg="#ff9800",
            fg="white",
            font=("Arial", 10, "bold"),
            padx=15,
            pady=8
        ).pack(side="left", padx=5)
        
        tk.Button(
            button_frame,
            text="💾 Gộp & Lưu",
            command=self.merge_and_save,
            bg="#4caf50",
            fg="white",
            font=("Arial", 10, "bold"),
            padx=15,
            pady=8
        ).pack(side="left", padx=5)
        
        # Status bar
        self.status_label = tk.Label(
            root,
            text="Sẵn sàng... | File extensions: " + ", ".join(self.file_extensions),
            font=("Arial", 9),
            bg="#263238",
            fg="white",
            anchor="w",
            padx=10,
            pady=5
        )
        self.status_label.pack(side="bottom", fill="x")
    
    def update_extensions(self):
        """Update file extensions filter"""
        ext_text = self.extension_entry.get()
        self.file_extensions = [ext.strip() for ext in ext_text.split(',')]
        self.update_status(f"✅ Cập nhật filter: {', '.join(self.file_extensions)}")
    
    def scan_folder_for_files(self, folder_path):
        """Recursively scan folder for files with specified extensions"""
        found_files = []
        
        for root, dirs, files in os.walk(folder_path):
            for file in files:
                file_path = os.path.join(root, file)
                file_ext = os.path.splitext(file)[1].lower()
                
                if file_ext in self.file_extensions:
                    found_files.append(file_path)
        
        return sorted(found_files)
    
    def on_drop(self, event):
        """Handle drag and drop event for both files and folders"""
        items = self.root.tk.splitlist(event.data)
        total_added = 0
        
        for item_path in items:
            # Remove curly braces if present (Windows issue)
            item_path = item_path.strip('{}')
            
            if os.path.isfile(item_path):
                # It's a file
                if item_path not in self.files_to_merge:
                    self.files_to_merge.append(item_path)
                    display_name = self.get_display_name(item_path)
                    self.file_listbox.insert(tk.END, display_name)
                    total_added += 1
            
            elif os.path.isdir(item_path):
                # It's a folder - scan for files
                self.update_status(f"🔍 Đang quét folder: {os.path.basename(item_path)}...")
                self.root.update_idletasks()
                
                found_files = self.scan_folder_for_files(item_path)
                
                for file_path in found_files:
                    if file_path not in self.files_to_merge:
                        self.files_to_merge.append(file_path)
                        display_name = self.get_display_name(file_path)
                        self.file_listbox.insert(tk.END, display_name)
                        total_added += 1
        
        if total_added > 0:
            self.update_status(f"✅ Đã thêm {total_added} file | Tổng: {len(self.files_to_merge)} file")
        else:
            self.update_status("⚠️ Không có file mới phù hợp được thêm")
    
    def get_display_name(self, file_path, max_length=80):
        """Get shortened display name for file"""
        if len(file_path) <= max_length:
            return file_path
        
        # Shorten path
        parts = file_path.split(os.sep)
        filename = parts[-1]
        
        if len(filename) > max_length - 10:
            return f"...{filename[-(max_length-10):]}"
        
        return f"...{os.sep}{os.sep.join(parts[-2:])}"
    
    def browse_files_or_folders(self, event=None):
        """Show menu to choose between browsing files or folders"""
        menu = tk.Menu(self.root, tearoff=0)
        menu.add_command(label="📂 Chọn Folder", command=self.browse_folder)
        menu.add_command(label="📄 Chọn File", command=self.browse_files)
        menu.post(event.x_root, event.y_root)
    
    def browse_folder(self):
        """Browse and select a folder"""
        folder_path = filedialog.askdirectory(title="Chọn folder để quét file")
        
        if not folder_path:
            return
        
        self.update_status(f"🔍 Đang quét folder: {os.path.basename(folder_path)}...")
        self.root.update_idletasks()
        
        found_files = self.scan_folder_for_files(folder_path)
        added_count = 0
        
        for file_path in found_files:
            if file_path not in self.files_to_merge:
                self.files_to_merge.append(file_path)
                display_name = self.get_display_name(file_path)
                self.file_listbox.insert(tk.END, display_name)
                added_count += 1
        
        self.update_status(
            f"✅ Đã quét folder '{os.path.basename(folder_path)}': "
            f"Tìm thấy {len(found_files)} file, thêm mới {added_count} file"
        )
    
    def browse_files(self):
        """Browse and select files"""
        files = filedialog.askopenfilenames(
            title="Chọn file để gộp",
            filetypes=[
                ("Code files", "*.dart *.java *.py *.js *.ts"),
                ("Config files", "*.xml *.json *.yaml *.yml"),
                ("Text files", "*.txt *.md"),
                ("All files", "*.*")
            ]
        )
        
        added_count = 0
        for file_path in files:
            if file_path not in self.files_to_merge:
                self.files_to_merge.append(file_path)
                display_name = self.get_display_name(file_path)
                self.file_listbox.insert(tk.END, display_name)
                added_count += 1
        
        if added_count > 0:
            self.update_status(f"✅ Đã thêm {added_count} file")
    
    def show_full_path(self, event):
        """Show full path of selected file"""
        selection = self.file_listbox.curselection()
        if selection:
            index = selection[0]
            full_path = self.files_to_merge[index]
            messagebox.showinfo("Đường dẫn đầy đủ", full_path)
    
    def remove_selected(self):
        """Remove selected files from list"""
        selected_indices = self.file_listbox.curselection()
        
        if not selected_indices:
            messagebox.showwarning("Cảnh báo", "Vui lòng chọn file cần xóa")
            return
        
        # Remove from end to start to avoid index shifting
        for index in reversed(selected_indices):
            self.file_listbox.delete(index)
            self.files_to_merge.pop(index)
        
        self.update_status(f"🗑️ Đã xóa {len(selected_indices)} file | Còn lại: {len(self.files_to_merge)} file")
    
    def clear_all(self):
        """Clear all files"""
        if not self.files_to_merge:
            return
        
        if messagebox.askyesno("Xác nhận", f"Bạn có chắc muốn xóa tất cả {len(self.files_to_merge)} file?"):
            self.files_to_merge.clear()
            self.file_listbox.delete(0, tk.END)
            self.update_status("🧹 Đã xóa tất cả file")
    
    def merge_and_save(self):
        """Merge all files and save to output file"""
        if not self.files_to_merge:
            messagebox.showwarning("Cảnh báo", "Chưa có file nào để gộp")
            return
        
        # Ask for save location
        output_file = filedialog.asksaveasfilename(
            title="Lưu file gộp",
            defaultextension=".txt",
            filetypes=[
                ("Text files", "*.txt"),
                ("Markdown files", "*.md"),
                ("All files", "*.*")
            ],
            initialfile=f"merged_files_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt"
        )
        
        if not output_file:
            return
        
        try:
            with open(output_file, 'w', encoding='utf-8') as outfile:
                # Write header
                outfile.write("=" * 80 + "\n")
                outfile.write(f"Merged Files - {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
                outfile.write(f"Total files: {len(self.files_to_merge)}\n")
                outfile.write(f"File extensions: {', '.join(self.file_extensions)}\n")
                outfile.write("=" * 80 + "\n\n")
                
                # Merge each file
                for i, file_path in enumerate(self.files_to_merge, 1):
                    filename = os.path.basename(file_path)
                    relative_path = os.path.relpath(file_path)
                    
                    # Write separator with relative path
                    outfile.write(f"\n{'=' * 9}/{filename}/{'=' * 9}\n")
                    outfile.write(f"Path: {relative_path}\n")
                    outfile.write("=" * (20 + len(filename)) + "\n\n")
                    
                    # Read and write file content
                    try:
                        with open(file_path, 'r', encoding='utf-8') as infile:
                            content = infile.read()
                            outfile.write(content)
                            
                            # Add newline if file doesn't end with one
                            if not content.endswith('\n'):
                                outfile.write('\n')
                    
                    except Exception as e:
                        outfile.write(f"[ERROR] Could not read file: {str(e)}\n")
                    
                    self.update_status(f"⏳ Đang xử lý... ({i}/{len(self.files_to_merge)})")
                    self.root.update_idletasks()
                
                # Write footer
                outfile.write(f"\n{'=' * 80}\n")
                outfile.write("End of merged files\n")
                outfile.write("=" * 80 + "\n")
            
            self.update_status(f"✅ Đã lưu file: {os.path.basename(output_file)}")
            
            # Ask if want to open the file
            if messagebox.askyesno("Thành công", 
                                  f"Đã gộp {len(self.files_to_merge)} file thành công!\n\n"
                                  f"File: {os.path.basename(output_file)}\n\n"
                                  f"Bạn có muốn mở file?"):
                try:
                    os.startfile(output_file)  # Windows
                except:
                    try:
                        import subprocess
                        subprocess.call(['open', output_file])  # Mac
                    except:
                        try:
                            subprocess.call(['xdg-open', output_file])  # Linux
                        except:
                            pass
        
        except Exception as e:
            messagebox.showerror("Lỗi", f"Không thể lưu file:\n{str(e)}")
            self.update_status(f"❌ Lỗi: {str(e)}")
    
    def update_status(self, message):
        """Update status bar"""
        self.status_label.config(text=message)


def main():
    root = TkinterDnD.Tk()
    app = FileMergerApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
