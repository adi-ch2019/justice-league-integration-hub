using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.WebJobs;
using Microsoft.Azure.WebJobs.Extensions.Http;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace HeroManager;

public static class UpdateHeroStatus
{
    [FunctionName("UpdateHeroStatus")]
    public static async Task<IActionResult> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "heroes/{name}/status")] HttpRequest req,
        string name,
        ILogger log)
    {
        log.LogInformation($"📡 Updating status for hero: {name}");

        var requestBody = await req.ReadAsStringAsync();
        var data = JsonSerializer.Deserialize<Dictionary<string, string>>(requestBody);

        if (data == null || !data.TryGetValue("status", out var status))
        {
            return new BadRequestObjectResult(new { error = "Status field required" });
        }

        // Simulate updating database
        log.LogInformation($"✅ {name} status updated to: {status}");

        return new OkObjectResult(new
        {
            hero = name,
            status = status,
            updatedAt = DateTime.UtcNow,
            message = "Status updated successfully"
        });
    }
}