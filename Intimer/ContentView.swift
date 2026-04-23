//
//  ContentView.swift
//  Intimer
//
//  Created by Moreno Kristovan on 20/04/26.
//

import SwiftUI
import Combine
import AudioToolbox

struct ContentView: View {
    
    @State private var interval = [
        IntervalModel(
        time: [12, 9, 1], // 2 min, 1.5 min, 15 sec "suposedly"
        title: "Sets",
        label: ["Exercise", "Rest", "Drink"],
        sound: "default",
        isOnSound: true,
        haptics: "heavy",
        isOnHaptics: true,
        isInfinite: false,
        cycle: 1)
        ,
        IntervalModel(
        time: [90, 90], // 2 min, 1.5 min, 15 sec "suposedly"
        title: "Steak cooking",
        label: ["Topside", "Bottom"],
        sound: "default",
        isOnSound: true,
        haptics: "heavy",
        isOnHaptics: true,
        isInfinite: false,
        cycle: 1)
        ,
        IntervalModel(
        time: [1800, 600], // 2 min, 1.5 min, 15 sec "suposedly"
        title: "Pomodoros",
        label: ["Work", "Rest"],
        sound: "default",
        isOnSound: true,
        haptics: "heavy",
        isOnHaptics: true,
        isInfinite: false,
        cycle: 1)
    ]
    @State private var currentSet = 0
    @State private var isLooping = false
    @State private var isRunning = false
    @State private var currentSegment = 0
    @State private var timeRemaining = 0
    
    let colors: [Color] = [.green, .blue, .orange, .purple, .red]
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
//    MARK: - Page View
    var body: some View {

        NavigationStack {

            VStack(spacing: 50) {
                
                // --- Simple Native Circular Timer ---
                ZStack {

                    Circle()
                        .stroke(lineWidth: 30)
                        .opacity(0.3)
                        .foregroundColor(.gray)
                    
                    // Progress fill
                    Circle()
                        .trim(from: 0.0, to: progressAmount)
                        .stroke(style: StrokeStyle(lineWidth: 32, lineCap: .round, lineJoin: .round))
                        .foregroundColor(colors[currentSegment % colors.count])
                        .rotationEffect(Angle(degrees: -90))
                        .animation(.linear(duration: 1.0), value: progressAmount)
                    
                    // Text inside circle
                    VStack(spacing: 8) {
                        Text(interval[currentSet].label[currentSegment].uppercased())
                            .font(.system(size:32))
                            .foregroundColor(colors[currentSegment % colors.count])
                        
                        Text(timeString(timeRemaining))
                            .font(.system(size: 60, design: .monospaced))
                            .fontWeight(.thin)
                    }
                }
                .padding(40)
                .gesture(
                    DragGesture()
                        .onEnded{ value in
                            
                            let swipeDistance = value.translation.width
                            
                            if swipeDistance < -50 {
                                goToNextSegment()
                            }else if swipeDistance > 50 {
                                goToPreviousSegment()
                            }
                            
                        }
                )
                .animation(.linear(duration: 0.3))
                
                // --- Controls ---
                HStack(spacing: 40) {
                    // Reset Button
                    Button(action: resetTimer) {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(isRunning ? .red : .gray.opacity(0.5))
                    }
                    
                    // Play/Pause Button
                    Button(action: { isRunning.toggle() }) {
                        Image(systemName: isRunning ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(isRunning ? .yellow : colors[currentSegment % colors.count])
                    }
                    
                    //Looping Button
                    Button(action: {isLooping.toggle()}){
                        Image(systemName: "repeat.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(isLooping ? colors[currentSegment % colors.count] : .gray.opacity(0.5))
                            
                    }
                }
            }
            .navigationTitle(interval[currentSet].title)
            .navigationBarTitleDisplayMode(.inline)
            
            
//            TODO: Make the thing bigger
//          MARK: - Timer logic
            .onReceive(timer) { _ in
                guard isRunning else { return }
                
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    // Segment finished! Play sound.
                    if interval[currentSet].isOnSound {
                        AudioServicesPlaySystemSound(1005)
                    }
                    
                    // If current segment
                    if currentSegment < interval[currentSet].time.count - 1 {
                        currentSegment += 1
                        timeRemaining = interval[currentSet].time[currentSegment]
                    } else {
                        // Finished all segments
                        if isLooping{
                            currentSegment = 0
                            timeRemaining = interval[currentSet].time[0]
                        }
                        else {
                            isRunning = false
                            currentSegment = 0
                            timeRemaining = interval[currentSet].time[0]
                        }
                        
                    }
                }
            }
            // Set initial time when the view loads
            .onAppear {
                timeRemaining = interval[currentSet].time[0]
                isLooping = interval[currentSet].isInfinite
            }
        }
    }
    
    // MARK: - Helpers
    
    // Calculates how full the circle should be (0.0 to 1.0)
    var progressAmount: CGFloat {
        let totalForCurrentSegment = CGFloat(interval[currentSet].time[currentSegment])
        // To avoid dividing by zero if a segment is 0 seconds
        if totalForCurrentSegment == 0 { return 0 }
        return CGFloat(timeRemaining) / totalForCurrentSegment
    }
    
    func resetTimer() {
        isRunning = false
        currentSegment = 0
        timeRemaining = interval[currentSet].time[0]
    }
    
    func timeString(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
    func goToNextSegment(){
        isRunning = false
        currentSegment = (currentSegment+1) % interval[currentSet].time.count
        timeRemaining = interval[currentSet].time[currentSegment]
    }
    func goToPreviousSegment(){
        isRunning = false
        currentSegment = currentSegment-1 < 0 ? interval[currentSet].time.count-1 : currentSegment-1
        timeRemaining = interval[currentSet].time[currentSegment]
    }
    func goToNextSet(){
        isRunning = false
        currentSet = (currentSet+1) % interval.count
        timeRemaining = interval[currentSet].time[0]
        currentSegment = 0
    }
    func goToPreviousSet(){
        isRunning = false
        currentSet = currentSet-1 < 0 ? interval.count-1 : currentSet-1
        timeRemaining = interval[currentSet].time[0]
        currentSegment = 0
    }
    func goToSpecificSet(index:Int){
        isRunning = false
        currentSet = index
        timeRemaining = interval[currentSet].time[0]
        currentSegment = 0
    }
    
}


// MARK: - CTV
#Preview {
    
    ContentView()
        .preferredColorScheme(.light)
}
