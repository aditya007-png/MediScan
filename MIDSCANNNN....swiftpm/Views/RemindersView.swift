import SwiftUI

struct Reminder: Identifiable, Codable {
    var id = UUID()
    var medicineName: String
    var dosage: String
    var time: Date
    var frequency: String
    var notes: String?
    var isActive: Bool = true
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: time)
    }
}

struct RemindersView: View {
    @State private var reminders: [Reminder] = []
    @State private var showAddSheet = false
    
    // Persistence key
    private let remindersKey = "savedReminders"
    
    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                if reminders.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(Theme.primaryGradient)
                            .opacity(0.3)
                        
                        VStack(spacing: 8) {
                            Text("No Reminders Yet")
                                .font(.title3)
                                .bold()
                            Text("Stay on track with your medication by adding a reminder.")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(reminders) { reminder in
                            ReminderRow(reminder: reminder)
                        }
                        .onDelete(perform: deleteReminders)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                }
                
                Spacer()
                
                Button(action: { showAddSheet = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add New Reminder")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.primaryGradient)
                    .cornerRadius(Theme.cornerRadius)
                    .padding()
                    .shadow(color: Theme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                }
            }
        }
        .navigationTitle("Reminders")
        .sheet(isPresented: $showAddSheet) {
            AddReminderView { newReminder in
                reminders.append(newReminder)
                saveReminders()
                NotificationManager.shared.scheduleReminder(for: newReminder)
            }
        }
        .onAppear(perform: loadReminders)
    }
    
    private func deleteReminders(at offsets: IndexSet) {
        offsets.forEach { index in
            let reminder = reminders[index]
            NotificationManager.shared.cancelReminder(id: reminder.id)
        }
        reminders.remove(atOffsets: offsets)
        saveReminders()
    }
    
    private func saveReminders() {
        if let encoded = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(encoded, forKey: remindersKey)
        }
    }
    
    private func loadReminders() {
        if let data = UserDefaults.standard.data(forKey: remindersKey),
           let decoded = try? JSONDecoder().decode([Reminder].self, from: data) {
            reminders = decoded
        }
    }
}

struct ReminderRow: View {
    let reminder: Reminder
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Theme.primary.opacity(0.1))
                    .frame(width: 45, height: 45)
                
                Image(systemName: "pills.fill")
                    .foregroundColor(Theme.primary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.medicineName)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                HStack(spacing: 10) {
                    Label(reminder.dosage, systemImage: "scalemass.fill")
                    Label(reminder.frequency, systemImage: "repeat")
                }
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(reminder.dateString)
                    .font(.caption2)
                    .foregroundColor(Theme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Theme.background)
                    .cornerRadius(4)
                
                Text(reminder.timeString)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Theme.primary.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: Theme.shadow, radius: 5, x: 0, y: 2)
        .padding(.vertical, 4)
    }
}

struct AddReminderView: View {
    @Environment(\.dismiss) var dismiss
    @State private var medicineName = ""
    @State private var dosage = ""
    @State private var time = Date()
    @State private var frequency = "Daily"
    @State private var notes = ""
    
    let frequencies = ["Daily", "Twice a day", "Every 8 hours", "Weekly", "As needed"]
    
    var onSave: (Reminder) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Medication Details")) {
                    TextField("Medicine Name", text: $medicineName)
                    TextField("Dosage (e.g., 500mg, 1 pill)", text: $dosage)
                }
                
                Section(header: Text("Schedule")) {
                    DatePicker("Reminder Date & Time", selection: $time, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    
                    Picker("Frequency", selection: $frequency) {
                        ForEach(frequencies, id: \.self) { freq in
                            Text(freq).tag(freq)
                        }
                    }
                }
                
                Section(header: Text("Additional Info")) {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newReminder = Reminder(
                            medicineName: medicineName,
                            dosage: dosage,
                            time: time,
                            frequency: frequency,
                            notes: notes.isEmpty ? nil : notes
                        )
                        onSave(newReminder)
                        dismiss()
                    }
                    .disabled(medicineName.isEmpty || dosage.isEmpty)
                }
            }
        }
    }
}
