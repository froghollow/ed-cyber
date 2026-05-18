# register the providers the script actually uses
for p in Microsoft.Resources \
         Microsoft.ContainerRegistry \
         Microsoft.Web \
         Microsoft.App \
         Microsoft.OperationalInsights \
         Microsoft.Insights \
         Microsoft.Network \
         Microsoft.Compute \
         Microsoft.KeyVault \
         Microsoft.EventGrid \
         Microsoft.OperationsManagement \
         Microsoft.Media; do
    az provider register --namespace $p
done
