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
            var data = JsonSerializer.Deserialize<SignalRequest>(requestBody);

            string responseMessage = data?.City?.ToLower() switch
            {
                "gotham" => $"🦇 Batman is responding to {data?.Threat} in {data?.City}!",
                "metropolis" => $"🦸 Superman is responding to {data?.Threat} in {data?.City}!",
                "themyscira" => $"⚔️ Wonder Woman is responding to {data?.Threat} in {data?.City}!",
                "atlantis" => $"🌊 Aquaman is responding to {data?.Threat} in {data?.City}!",
                "central city" => $"⚡ The Flash is responding to {data?.Threat} in {data?.City}!",
                _ => $"🦸 Justice League is responding to {data?.Threat} in {data?.City}!"
            };

            return new OkObjectResult(new
            {
                message = responseMessage,
                timestamp = System.DateTime.UtcNow,
                hero = data?.Hero,
                threat = data?.Threat,
                city = data?.City
            });
        }

        private class SignalRequest
        {
            public string? City { get; set; }
            public string? Threat { get; set; }
            public string? Hero { get; set; }
        }
    }
}