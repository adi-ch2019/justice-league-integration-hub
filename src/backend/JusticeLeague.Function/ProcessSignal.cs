using System.IO;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Azure.WebJobs;
using Microsoft.Azure.WebJobs.Extensions.Http;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace JusticeLeague.Function
{
    public static class ProcessSignal
    {
        [FunctionName("ProcessSignal")]
        public static async Task<IActionResult> Run(
            [HttpTrigger(AuthorizationLevel.Function, "get", "post", Route = null)] HttpRequest req,
            ILogger log)
        {
            log.LogInformation("🦸 Justice League: Signal received!");

            string requestBody = await new StreamReader(req.Body).ReadToEndAsync();
            dynamic data = JsonSerializer.Deserialize<dynamic>(requestBody);

            string hero = data?.hero ?? "Unknown Hero";
            string threat = data?.threat ?? "Unknown Threat";
            string city = data?.city ?? "Unknown City";

            // DC Comics Logic
            string responseMessage = city.ToLower() switch
            {
                "gotham" => $"🦇 Batman is responding to {threat} in {city}!",
                "metropolis" => $"🦸 Superman is responding to {threat} in {city}!",
                "themyscira" => $"⚔️ Wonder Woman is responding to {threat} in {city}!",
                "atlantis" => $"🌊 Aquaman is responding to {threat} in {city}!",
                "central city" => $"⚡ The Flash is responding to {threat} in {city}!",
                _ => $"🦸 Justice League is responding to {threat} in {city}!"
            };

            return new OkObjectResult(new
            {
                message = responseMessage,
                timestamp = System.DateTime.UtcNow,
                hero = hero,
                threat = threat,
                city = city
            });
        }
    }
}