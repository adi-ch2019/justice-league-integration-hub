using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.WebJobs;
using Microsoft.Azure.WebJobs.Extensions.Http;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace ThreatAnalyzer;

public static class AnalyzeThreat
{
    [FunctionName("AnalyzeThreat")]
    public static async Task<IActionResult> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "threats/analyze")] HttpRequest req,
        ILogger log)
    {
        log.LogInformation("🛡️ Analyzing incoming threat");

        var requestBody = await req.ReadAsStringAsync();
        var threat = JsonSerializer.Deserialize<Threat>(requestBody);

        if (threat == null || string.IsNullOrEmpty(threat.Location))
        {
            return new BadRequestObjectResult(new { error = "Invalid threat data" });
        }

        // Simulate threat analysis
        log.LogInformation($"🌍 Threat at {threat.Location} - Level: {threat.Level}");

        // Determine response
        var response = threat.Level switch
        {
            "Critical" => new { action = "Avengers Assembled! All heroes called.", priority = 1 },
            "High" => new { action = "Sending closest hero team.", priority = 2 },
            "Medium" => new { action = "Alerting local superhero.", priority = 3 },
            _ => new { action = "Monitoring situation.", priority = 4 }
        };

        return new OkObjectResult(new
        {
            threat = threat,
            analysis = response,
            analyzedAt = DateTime.UtcNow
        });
    }

    private class Threat
    {
        public string Location { get; set; } = string.Empty;
        public string Level { get; set; } = "Medium";
        public string Description { get; set; } = string.Empty;
    }
}