using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Activity;
using Toybox.Math;

class VariableIndexFieldView extends WatchUi.SimpleDataField {

    // 60-second rolling window for real-time pacing feedback
    private var powerBuffer;
    private var bufferIndex;
    private var sampleCount;
    private const WINDOW_SIZE = 60;
    private const NP_WINDOW = 30;

    function initialize() {
        SimpleDataField.initialize();
        label = "VI";

        // Initialize rolling buffer for 60 seconds of power data
        powerBuffer = new [WINDOW_SIZE];
        for (var i = 0; i < WINDOW_SIZE; i++) {
            powerBuffer[i] = 0.0;
        }
        bufferIndex = 0;
        sampleCount = 0;
    }

    // Called each second with new activity info
    function compute(info) {
        var currentPower = null;

        // Get current power from activity info
        if (info has :currentPower && info.currentPower != null) {
            currentPower = info.currentPower.toFloat();
        }

        // If no power data, return placeholder
        if (currentPower == null || currentPower < 0) {
            return "---";
        }

        // Add current power to rolling buffer
        powerBuffer[bufferIndex] = currentPower;
        bufferIndex = (bufferIndex + 1) % WINDOW_SIZE;
        if (sampleCount < WINDOW_SIZE) {
            sampleCount++;
        }

        // Need at least 30 seconds for meaningful NP calculation
        if (sampleCount < NP_WINDOW) {
            var secondsRemaining = NP_WINDOW - sampleCount;
            return secondsRemaining.format("%d") + "s";
        }

        // Calculate average power over the window
        var totalPower = 0.0;
        for (var i = 0; i < sampleCount; i++) {
            totalPower += powerBuffer[i];
        }
        var avgPower = totalPower / sampleCount;

        // Avoid division by zero
        if (avgPower < 1.0) {
            return "---";
        }

        // Calculate NP using 30-second rolling averages within our window
        var sumPower4th = 0.0;
        var countNpSamples = 0;

        // Calculate 30s rolling averages and their 4th powers
        var numFullAverages = sampleCount - NP_WINDOW + 1;
        for (var i = 0; i < numFullAverages; i++) {
            var sum30s = 0.0;
            for (var j = 0; j < NP_WINDOW; j++) {
                var idx = (bufferIndex - sampleCount + i + j + WINDOW_SIZE) % WINDOW_SIZE;
                sum30s += powerBuffer[idx];
            }
            var avg30s = sum30s / NP_WINDOW;
            var power4th = avg30s * avg30s * avg30s * avg30s;
            sumPower4th += power4th;
            countNpSamples++;
        }

        if (countNpSamples == 0) {
            return "---";
        }

        // Calculate NP (4th root of average of 4th powers)
        var avgPower4th = sumPower4th / countNpSamples;
        var np = Math.pow(avgPower4th, 0.25);

        // Calculate Variable Index
        var vi = np / avgPower;

        // Return VI formatted to 2 decimal places
        return vi.format("%.2f");
    }
}
