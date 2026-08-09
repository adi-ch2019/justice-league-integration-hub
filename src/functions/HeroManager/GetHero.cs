using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.WebJobs;
using Microsoft.Azure.WebJobs.Extensions.Http;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace HeroManager;

public static class GetHero
{
    [FunctionName("GetHero")]
    public static async Task<IActionResult> Run(
        [HttpTrigger(AuthorizationLevel.Function, "get", Route = "heroes/{name}")] HttpRequest req,
        string name,
        ILogger log)
    {
        log.LogInformation($"🦸 Getting hero: {name}");

        // Simulated hero database
        var heroes = new Dictionary<string, object>
        {
            ["superman"] = new { Name = "Superman", Alias = "Clark Kent", Power = "Flight, Strength", Status = "Active" },
            ["batman"] = new { Name = "Batman", Alias = "Bruce Wayne", Power = "Intellect, Wealth", Status = "Active" },
            ["wonderwoman"] = new { Name = "Wonder Woman", Alias = "Diana Prince", Power = "Super Strength, Lasso", Status = "Active" }
        };

        var heroKey = name.ToLower();
        if (heroes.TryGetValue(heroKey, out var hero))
        {
            return new OkObjectResult(hero);
        }

        return new NotFoundObjectResult(new { error = "Hero not found in database" });
    }
}